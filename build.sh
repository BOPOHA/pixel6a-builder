#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
set -euo pipefail
umask 022

die() {
    printf '%s\n' "$*" >&2
    exit 1
}

repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)

[[ $EUID == 0 ]] || die 'Run the build as root.'
[[ -f /etc/os-release ]] || die 'Use a Fedora build host.'
source /etc/os-release
[[ $ID == fedora ]] || die 'Use a Fedora build host.'
for tool in dnf5 dracut mkbootimg avbtool setfiles mkfs.ext4; do
    command -v "$tool" >/dev/null || die "Install $tool on the build host."
done
if [[ $(uname -m) != aarch64 ]]; then
    grep -qx enabled /proc/sys/fs/binfmt_misc/qemu-aarch64 2>/dev/null ||
        die 'Use a Fedora aarch64 host or enable aarch64 execution with QEMU binfmt.'
    export DRACUT_LDCONFIG=true
fi

out=$repo/out
mkdir -p -m 0755 -- "$out"
work=$(mktemp -d "$out/.build.XXXXXXXX")
root=$work/root
pair=$work/images
cleanup() {
    if mountpoint -q "$root"; then
        umount --recursive "$root" || {
            printf 'Unmount %s before you remove the build files.\n' "$root" >&2
            return 1
        }
    fi
    rm -rf -- "$work"
}
trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

mkdir -m 0755 -- "$root"
mkdir -m 0700 -- "$pair"
mount --bind "$root" "$root"
install -d -m 0755 "$root"/{proc,sys,dev,run}
for path in proc sys dev; do
    mount --rbind "/$path" "$root/$path"
    mount --make-rslave "$root/$path"
done
mount -t tmpfs tmpfs "$root/run"

dnf=(
    dnf5 --releasever=45 --forcearch=aarch64 --installroot="$root"
    --repo=fedora,updates --setopt=install_weak_deps=false --setopt=gpgcheck=true -y
)
"${dnf[@]}" --use-host-config --nogpgcheck install fedora-gpg-keys
fedora_key=file://$root/usr/share/pki/rpm-gpg/RPM-GPG-KEY-fedora-45-aarch64
"${dnf[@]}" --use-host-config \
    --setopt="fedora.gpgkey=$fedora_key" --setopt="updates.gpgkey=$fedora_key" install \
    fedora-release \
    fedora-repos \
    dnf5 \
    dnf5-plugins

# Copy the host DNS settings to enable COPR in the image root.
install -m 0644 /etc/resolv.conf "$root/etc/resolv.conf"
chroot "$root" dnf5 -y copr enable vorona/pixel6a-copr fedora-45-aarch64
rm -- "$root/etc/resolv.conf"

copr_repo=copr:copr.fedorainfracloud.org:vorona:pixel6a-copr
"${dnf[@]}" --repo="$copr_repo" --best install \
    systemd \
    systemd-udev \
    dracut \
    bash \
    coreutils \
    util-linux \
    e2fsprogs \
    kmod \
    passwd \
    shadow-utils \
    selinux-policy-targeted \
    policycoreutils \
    libselinux-utils \
    dbus-broker \
    iproute \
    NetworkManager \
    NetworkManager-wifi \
    wpa_supplicant \
    bluez \
    kernel-pixel6a
"${dnf[@]}" install \
    @phosh-desktop \
    xorg-x11-server-Xwayland \
    grim \
    seatd \
    wtype \
    upower \
    gnome-keyring \
    gnome-bluetooth \
    stevia \
    stevia-phosh-osk-provider \
    greetd \
    authselect \
    systemd-pam
chroot "$root" useradd --uid 1000 --create-home pixel6a
chroot "$root" authselect select local --force
cp -a --no-preserve=ownership "$repo/system-config/." "$root/"
systemctl --root="$root" enable greetd.service NetworkManager.service
read -r uuid < /proc/sys/kernel/random/uuid
printf 'UUID=%s / ext4 defaults,x-systemd.growfs 0 1\n' "$uuid" > "$root/etc/fstab"
chmod 0644 "$root/etc/fstab"

kernel_images=("$root"/usr/lib/modules/*/Image.lz4)
[[ ${#kernel_images[@]} == 1 && -f ${kernel_images[0]} && -s ${kernel_images[0]} ]] ||
    die 'Expected one Pixel 6a kernel image.'
kernel=${kernel_images[0]}
kernel_dir=${kernel%/*}
kernel_release=${kernel_dir##*/}
initramfs=$work/initramfs.img
boot_image=$pair/boot.img
mkdir "$work/dracut-conf"
export DRACUT_INSTALL=/usr/lib/dracut/dracut-install
dracut --sysroot "$root" --tmpdir "$work" --conf "$repo/config/dracut.conf" \
    --confdir "$work/dracut-conf" --logfile "$work/dracut.log" "$initramfs" "$kernel_release"

cmdline="$(< "$repo/config/boot.cmdline") root=UUID=$uuid"
mkbootimg --header_version 4 --os_version 17.0.0 --os_patch_level 2026-12 \
    --kernel "$kernel" --ramdisk "$initramfs" --cmdline "$cmdline" --output "$boot_image"
read -r salt _ < <(sha256sum "$boot_image")
avbtool add_hash_footer --image "$boot_image" --partition_name boot \
    --partition_size 67108864 --algorithm NONE --hash_algorithm sha256 --salt "$salt"
chmod 0600 "$boot_image"
install -D -m 0600 "$initramfs" "$root/boot/initramfs-$kernel_release.img"

setfiles -F -e "$root/proc" -e "$root/sys" -e "$root/dev" -e "$root/run" \
    -r "$root" "$root/etc/selinux/targeted/contexts/files/file_contexts" "$root"
umount --recursive "$root"
userdata_image=$pair/userdata.img
install -m 0600 /dev/null "$userdata_image"
truncate -s 8G "$userdata_image"
mkfs.ext4 -F -b 4096 -L fedora-root -U "$uuid" -d "$root" "$userdata_image"

chown --reference="$repo" "$pair" "$pair/"*
published=$out/images.${work##*.}
mv --update=none-fail -T -- "$pair" "$published"
printf 'Built %s/boot.img and %s/userdata.img.\n' "$published" "$published"
