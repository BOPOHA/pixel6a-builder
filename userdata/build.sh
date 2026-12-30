#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
set -euo pipefail

repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
source "$repo/scripts/root.sh"
[[ $# == 0 ]] || die 'Usage: bash userdata/build.sh'
command -v mkfs.ext4 >/dev/null || die 'Install e2fsprogs on the build host.'
work=$repo/build/userdata
prepare_root "$@"

# The driver dependencies select the matching Pixel 6a kernel.
"${dnf[@]}" --repo="$copr_repo,fedora-cisco-openh264" --best install \
    "${KERNEL_PACKAGE:-kernel-pixel6a >= 7.3.0-19}" \
    'pixel6a-runtime >= 1.0-36' \
    'pixel6a-camera >= 7.3.0-11' \
    selinux-policy-targeted \
    wpa_supplicant \
    @phosh-desktop \
    acl \
    chrony \
    cracklib-dicts \
    dbus-daemon \
    desktop-file-utils \
    dtc \
    ffmpeg-free \
    gnome-control-center \
    gstreamer1-plugin-libav \
    grim \
    libcamera-gstreamer \
    libcamera-tools \
    neard-tools \
    mpv \
    nautilus \
    pipewire-plugin-libcamera \
    seatd \
    snapshot \
    wtype \
    xdg-desktop-portal-gtk \
    upower \
    gnome-keyring \
    gnome-bluetooth \
    systemd-pam \
    v4l-utils
cp -a --no-preserve=ownership "$repo/system-config/." "$root/"
chmod 0700 "$root/root" "$root/root/.ssh"
chmod 0600 "$root/root/.ssh/authorized_keys"
# Use the same account settings as the runtime helpers.
session_identity=$(python3 "$root/usr/libexec/pixel6a/session.py" \
    --config "$root/etc/pixel6a/session.conf" identity)
read -r session_user session_uid <<< "$session_identity"
chroot "$root" useradd --uid "$session_uid" --groups audio,video,render,input \
    --create-home "$session_user"
sed "s/@SESSION_USER@/$session_user/g" "$repo/userdata/greetd.toml.in" > "$root/etc/greetd/config.toml"
chmod 0644 "$root/etc/greetd/config.toml"
chroot "$root" authselect select local --force
chroot "$root" dconf update
install -m 0644 /dev/null "$root/.pixel6a-fedora-root"
# Use the build time as the minimum system clock value on first boot.
install -m 0644 /dev/null "$root/usr/lib/clock-epoch"
# Select greetd as the image display manager.
systemctl --root="$root" disable phrog.service
# Apply the service defaults from the installed Pixel 6a RPMs.
pixel6a_units=()
for unit in "$root"/usr/lib/systemd/system/pixel6a-*; do
    if [[ -f $unit ]]; then
        pixel6a_units+=("${unit##*/}")
    fi
done
(( ${#pixel6a_units[@]} > 0 )) || die 'No Pixel 6a systemd units are installed.'
systemctl --root="$root" preset "${pixel6a_units[@]}"
systemctl --root="$root" --force enable \
    greetd.service NetworkManager.service ModemManager.service sshd.service chronyd.service
printf 'PARTLABEL=userdata / ext4 defaults,x-systemd.growfs 0 1\n' > "$root/etc/fstab"
chmod 0644 "$root/etc/fstab"

# Request SELinux relabeling on first boot.
# A child user namespace cannot set security.selinux attributes.
: > "$root/.autorelabel"
chmod 0644 "$root/.autorelabel"

unmount_root
image=$work/userdata.img
install -m 0600 /dev/null "$image"
truncate -s 3G "$image"
mkfs.ext4 -F -b 4096 -L fedora-root -d "$root" "$image"
chown 0:0 "$image"
mv -fT -- "$image" "$repo/userdata.img"
printf 'Built %s/userdata.img.\n' "$repo"
