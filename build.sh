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
    command -v sudo >/dev/null || die 'Run make build from a root shell or install sudo.'
    exec sudo -- bash "$repo/build.sh"
fi

[[ -f /etc/os-release ]] || die 'Use a Fedora 45 build host.'
source /etc/os-release
[[ $ID == fedora && $VERSION_ID == 45 ]] || die 'Use a Fedora 45 build host.'
if [[ $(uname -m) != aarch64 ]]; then
    grep -qx enabled /proc/sys/fs/binfmt_misc/qemu-aarch64 2>/dev/null ||
        die 'Use a Fedora aarch64 host or enable aarch64 execution with QEMU binfmt.'
fi

host_packages=(android-tools binutils cpio dracut e2fsprogs fedora-gpg-keys
               kmod lz4 policycoreutils rpm util-linux)
if ! rpm -q "${host_packages[@]}" >/dev/null; then
    dnf --disablerepo='*' --enablerepo=fedora --enablerepo=updates -y install \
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
mkdir -- "$work/boot"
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
    dnf --releasever=45 --forcearch=aarch64 --installroot="$root"
    --setopt=install_weak_deps=false --setopt=gpgcheck=true -y
)
rpmkeys --root "$root" --import /usr/share/pki/rpm-gpg/RPM-GPG-KEY-fedora-45-aarch64
"${dnf[@]}" --use-host-config --repo=fedora,updates install \
    fedora-release fedora-repos fedora-gpg-keys

install -D -m 0644 "$repo/config/pixel6a-copr.repo" "$root/etc/yum.repos.d/pixel6a-copr.repo"
key_path=usr/share/pki/rpm-gpg/RPM-GPG-KEY-pixel6a-copr
install -D -m 0644 "$repo/config/RPM-GPG-KEY-pixel6a-copr" "$root/$key_path"
rpmkeys --root "$root" --import "$root/$key_path"
"${dnf[@]}" --repo=fedora,updates,pixel6a-copr install \
    dnf5 systemd systemd-udev dracut bash coreutils \
    util-linux e2fsprogs kmod passwd shadow-utils selinux-policy-targeted \
    policycoreutils libselinux-utils dbus-broker iproute NetworkManager NetworkManager-wifi \
    wpa_supplicant bluez kernel-pixel6a-7.3-51.fc45.aarch64
kernel_release=$(rpm --root "$root" -q --provides kernel-pixel6a |
    awk '$1 == "kernel-pixel6a-uname-r" && $2 == "=" { print $3 }')
[[ $kernel_release == 7.3.0-pixel6a.51.fc45.aarch64 ]] || die 'The installed kernel must be Fedora 45 Pixel 6a kernel 51.'
"${dnf[@]}" --repo=fedora,updates install @phosh-desktop \
    xorg-x11-server-Xwayland grim seatd wtype upower gnome-keyring gnome-bluetooth \
    stevia stevia-phosh-osk-provider greetd authselect systemd-pam
test -x "$root/usr/bin/phosh-session"
chroot "$root" useradd --uid 1000 --create-home pixel6a
chroot "$root" authselect select local --force
install -D -m 0644 "$repo/config/greetd.toml" "$root/etc/greetd/config.toml"
install -D -m 0644 "$repo/config/phoc.ini" "$root/etc/phoc/phoc.ini"
systemctl --root="$root" enable greetd.service NetworkManager.service
sed -i 's/^SELINUX=.*/SELINUX=permissive/' "$root/etc/selinux/config"
install -D -m 0644 "$repo/config/50-pixel6a-reboot.conf" \
    "$root/usr/lib/systemd/system/systemd-reboot.service.d/50-pixel6a-reboot.conf"
uuid=$(blkid -s UUID -o value "$loop")
printf 'UUID=%s / ext4 defaults,x-systemd.growfs 0 1\n' "$uuid" > "$root/etc/fstab"
chmod 0644 "$root/etc/fstab"
touch "$root/.pixel6a-fedora-root"
chmod 0644 "$root/.pixel6a-fedora-root"
bash "$repo/scripts/build-boot.sh" "$repo" "$root" "$kernel_release" "$work/boot"
install -m 0600 "$work/boot/boot.img" "$pair/boot.img"

setfiles -F -e "$root/proc" -e "$root/sys" -e "$root/dev" -e "$root/run" \
    -r "$root" "$root/etc/selinux/targeted/contexts/files/file_contexts" "$root"
umount --recursive "$root"
losetup -d "$loop"
loop=

e2fsck -fn "$pair/userdata.img"
(
    cd -- "$pair"
    umask 077
    sha256sum boot.img userdata.img > SHA256SUMS
)
chown --reference="$repo" "$pair" "$pair/"*
published=$out/images.${work##*.}
mv -nT -- "$pair" "$published"
[[ ! -d $pair ]] || die 'The image output directory already exists.'
printf 'Built %s/boot.img and %s/userdata.img.\n' "$published" "$published"
