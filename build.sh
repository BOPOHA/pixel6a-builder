#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
set -euo pipefail
umask 022

die() {
    printf '%s\n' "$*" >&2
    exit 1
}

repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
if [[ $EUID != 0 ]]; then
    command -v sudo >/dev/null || die 'Run make build as root or configure passwordless sudo.'
    exec sudo -n -- bash "$repo/build.sh"
fi

[[ -f /etc/os-release ]] || die 'Use a Fedora build host.'
source /etc/os-release
[[ $ID == fedora ]] || die 'Use a Fedora build host.'
command -v dnf5 >/dev/null || die 'Install DNF5 on the build host.'
if [[ $(uname -m) != aarch64 ]]; then
    grep -qx enabled /proc/sys/fs/binfmt_misc/qemu-aarch64 2>/dev/null ||
        die 'Use a Fedora aarch64 host or enable aarch64 execution with QEMU binfmt.'
fi

host_packages=(
    android-tools
    binutils
    cpio
    dracut
    e2fsprogs
    kmod
    lz4
    policycoreutils
    rpm
    util-linux
)
if ! rpm -q "${host_packages[@]}" >/dev/null; then
    dnf5 --disablerepo='*' --enablerepo=fedora --enablerepo=updates -y install \
        "${host_packages[@]}"
fi
if [[ ! -c /dev/loop-control ]]; then
    modprobe loop
fi
losetup --find >/dev/null || die 'Make a loop device available on the build host.'

out=$repo/out
mkdir -p -m 0755 -- "$out"
work=$(mktemp -d "$out/.build.XXXXXXXX")
root=$work/root
pair=$work/images
loop=
cleanup() {
    if mountpoint -q "$root"; then
        umount --recursive "$root" || {
            printf 'Unmount %s before you remove the build files.\n' "$root" >&2
            return 1
        }
    fi
    if [[ -n $loop ]]; then
        losetup -d "$loop" || return
    fi
    rm -rf -- "$work"
}
trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

mkdir -m 0755 -- "$root"
mkdir -m 0700 -- "$pair"
install -m 0600 /dev/null "$pair/userdata.img"
truncate -s 8G "$pair/userdata.img"
loop=$(losetup --find --show --sector-size 4096 "$pair/userdata.img")
mkfs.ext4 -F -L fedora-root "$loop"
mount "$loop" "$root"
chmod 0755 "$root"
install -d -m 0755 "$root"/{proc,sys,dev,run}
for path in proc sys dev; do
    mount --rbind "/$path" "$root/$path"
    mount --make-rslave "$root/$path"
done
mount -t tmpfs tmpfs "$root/run"

dnf=(
    dnf5 --releasever=45 --forcearch=aarch64 --installroot="$root"
    --setopt=install_weak_deps=false --setopt=gpgcheck=true -y
)
fedora_repos=(--use-host-config --repo=fedora,updates)
"${dnf[@]}" "${fedora_repos[@]}" --nogpgcheck install fedora-gpg-keys
fedora_key=file://$root/usr/share/pki/rpm-gpg/RPM-GPG-KEY-fedora-45-aarch64
"${dnf[@]}" "${fedora_repos[@]}" \
    --setopt="fedora.gpgkey=$fedora_key" --setopt="updates.gpgkey=$fedora_key" install \
    fedora-release \
    fedora-repos \
    dnf5 \
    dnf5-plugins

# Give the new image root DNS access while DNF enables COPR.
install -m 0644 /etc/resolv.conf "$root/etc/resolv.conf"
chroot "$root" dnf5 -y copr enable vorona/pixel6a-copr fedora-45-aarch64
rm -- "$root/etc/resolv.conf"

copr_repo=copr:copr.fedorainfracloud.org:vorona:pixel6a-copr
"${dnf[@]}" "--repo=fedora,updates,$copr_repo" --best install \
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
kernel_release=$(rpm --root "$root" -q --provides kernel-pixel6a |
    awk '$1 == "kernel-pixel6a-uname-r" && $2 == "=" { print $3 }')
[[ $kernel_release =~ ^[[:alnum:]_.+-]+$ ]] ||
    die 'The installed kernel-pixel6a package must provide one kernel release.'
"${dnf[@]}" --repo=fedora,updates install \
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
uuid=$(blkid -s UUID -o value "$loop")
printf 'UUID=%s / ext4 defaults,x-systemd.growfs 0 1\n' "$uuid" > "$root/etc/fstab"
chmod 0644 "$root/etc/fstab"

kernel=$root/usr/lib/modules/$kernel_release/Image.lz4
initramfs=$work/initramfs.img
boot_image=$pair/boot.img
mkdir "$work/dracut-conf"
export DRACUT_INSTALL=/usr/lib/dracut/dracut-install
if [[ $(uname -m) != aarch64 ]]; then
    export DRACUT_LDCONFIG=true
fi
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
losetup -d "$loop"
loop=

chown --reference="$repo" "$pair" "$pair/"*
published=$out/images.${work##*.}
mv -nT -- "$pair" "$published"
[[ ! -d $pair ]] || die 'The image output directory already exists.'
printf 'Built %s/boot.img and %s/userdata.img.\n' "$published" "$published"
