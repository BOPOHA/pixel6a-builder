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
    "${KERNEL_PACKAGE:-kernel-pixel6a}" \
    'pixel6a-boot-support >= 1-6' \
    'pixel6a-runtime >= 1-6' \
    pixel6a-mfc \
    pixel6a-gstreamer-v4l2 \
    selinux-policy-targeted \
    wpa_supplicant \
    pixel6a-phosh-gdk \
    @phosh-desktop \
    acl \
    alsa-utils \
    chrony \
    dbus-daemon \
    desktop-file-utils \
    dtc \
    ffmpeg-free \
    gnome-control-center \
    gstreamer1-plugin-libav \
    grim \
    libcamera-tools \
    mpv \
    nautilus \
    pipewire-utils \
    python3-gobject \
    seatd \
    wtype \
    upower \
    gnome-keyring \
    gnome-bluetooth \
    pipewire \
    systemd-pam \
    v4l-utils \
    zenity
cp -a --no-preserve=ownership "$repo/system-config/." "$root/"
chmod 0755 "$root/usr/libexec/pixel6a/first-password.sh" "$root/usr/libexec/pixel6a/showtime-launch.sh"
chmod 0700 "$root/root" "$root/root/.ssh"
chmod 0600 "$root/root/.ssh/authorized_keys"
chroot "$root" useradd --uid 1000 --groups audio,video,render,input --create-home pixel6a
chroot "$root" authselect select local --force
chroot "$root" dconf update
install -m 0644 /dev/null "$root/.pixel6a-fedora-root"
# Use the build time as the minimum system clock value on first boot.
install -m 0644 /dev/null "$root/usr/lib/clock-epoch"
# Use the runtime NFC service instead of the old startup service.
systemctl --root="$root" disable pixel6a-nfc-setup51.service
# Select greetd as the image display manager.
systemctl --root="$root" disable phrog.service
systemctl --root="$root" --force enable \
    greetd.service NetworkManager.service sshd.service chronyd.service pixel6a-usb.service \
    pixel6a-firmware.service \
    pixel6a-battery-setup.service pixel6a-charge-policy.timer pixel6a-wifi-setup.service \
    pixel6a-cpu-guard.service pixel6a-audio-setup.service pixel6a-audio-ready.service \
    pixel6a-audio-state.service pixel6a-bluetooth-setup.service pixel6a-display-setup.service \
    pixel6a-gpu-setup.service pixel6a-gpu-monitor.service pixel6a-camera-gpio-setup.service \
    pixel6a-nfc-setup.service pixel6a-media-keys.service pixel6a-display-wake.service \
    pixel6a-mfc.service pixel6a-first-password.service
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
