#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
set -euo pipefail
umask 022
export LANG=C LC_ALL=C

die() {
    printf '%s\n' "$*" >&2
    exit 1
}

namespace=(
    unshare --user --mount --pid --fork --kill-child --forward-signals
    --map-auto --map-root-user
)
# Map the host user and subordinate IDs in a private namespace.
if [[ $EUID -ne 0 ]]; then
    for tool in unshare newuidmap newgidmap; do
        command -v "$tool" >/dev/null || die "Install $tool on the build host."
    done
    exec "${namespace[@]}" -- bash -- "${BASH_SOURCE[0]}" "$@"
fi

repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
export PIXEL6A_AUTHORIZED_KEYS= PIXEL6A_SSH_HOST_KEY=
if [[ -s $repo/system-config/root/.ssh/authorized_keys ]]; then
    command -v ssh-keygen >/dev/null || die 'Install openssh-clients on the build host.'
    ssh-keygen -l -f "$repo/system-config/root/.ssh/authorized_keys" >/dev/null
    export PIXEL6A_AUTHORIZED_KEYS=$repo/system-config/root/.ssh/authorized_keys
fi

# Check the full UID and GID range used by RPM packages.
for map in uid_map gid_map; do
    mapped=0
    while read -r inner outer count; do
        (( inner <= mapped )) || break
        if (( inner + count > mapped )); then
            mapped=$((inner + count))
        fi
    done < "/proc/self/$map"
    (( mapped >= 65536 )) || die "The $map must cover IDs 0 through 65535. Check /etc/subuid and /etc/subgid."
done

[[ -f /etc/os-release ]] || die 'Use a Fedora build host.'
source /etc/os-release
[[ $ID == fedora ]] || die 'Use a Fedora build host.'
for tool in dnf5 dracut lz4 mkbootimg avbtool mkfs.ext4; do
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
    local rc=$? command
    if [[ -d $root ]] && mountpoint -q "$root"; then
        if ! umount --recursive "$root"; then
            printf 'Failed to unmount %s.\n' "$root" >&2
            printf 'Run this command from the host shell:\n' >&2
            printf -v command 'if mountpoint -q %q; then umount --recursive %q || exit 1; fi; rm -rf -- %q' "$root" "$root" "$work"
            printf ' %q' "${namespace[@]}" -- bash -c "$command" >&2
            printf '\n' >&2
            (( rc != 0 )) || rc=1
            return "$rc"
        fi
    fi
    if [[ -d $work ]]; then
        rm -rf -- "$work" || {
            printf 'Failed to remove %s. Run this command from the host shell:\n' "$work" >&2
            printf ' %q' "${namespace[@]}" -- rm -rf -- "$work" >&2
            printf '\n' >&2
            (( rc != 0 )) || rc=1
            return "$rc"
        }
    fi
    return "$rc"
}
trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

mkdir -m 0755 -- "$root"
mkdir -m 0700 -- "$pair"
mount --bind "$root" "$root"
mount --make-private "$root"
install -d -m 0755 "$root"/{proc,sys,dev,run}

# Use fresh mounts so recursive cleanup has no inherited child mounts.
mount -t proc proc "$root/proc"
mount -t tmpfs tmpfs "$root/dev"
for device in null zero full random urandom tty; do
    touch "$root/dev/$device"
    mount --bind "/dev/$device" "$root/dev/$device"
done
install -d -m 0755 "$root/dev/pts"
install -d -m 1777 "$root/dev/shm"
mount -t devpts -o newinstance,ptmxmode=0666,mode=0620,gid=5 devpts "$root/dev/pts"
mount -t tmpfs -o mode=1777 tmpfs "$root/dev/shm"
ln -s pts/ptmx "$root/dev/ptmx"
ln -s /proc/self/fd "$root/dev/fd"
ln -s /proc/self/fd/0 "$root/dev/stdin"
ln -s /proc/self/fd/1 "$root/dev/stdout"
ln -s /proc/self/fd/2 "$root/dev/stderr"
for path in block bus class dev devices module; do
    install -d -m 0755 "$root/sys/$path"
    mount --bind "/sys/$path" "$root/sys/$path"
    mount -o remount,bind,ro "$root/sys/$path"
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
    dnf5-plugins

# Copy the host DNS settings to enable COPR in the image root.
install -m 0644 /etc/resolv.conf "$root/etc/resolv.conf"
chroot "$root" dnf5 -y copr enable vorona/pixel6a-copr fedora-45-aarch64
rm -- "$root/etc/resolv.conf"

copr_repo=copr:copr.fedorainfracloud.org:vorona:pixel6a-copr
# The driver dependencies select the matching Pixel 6a kernel.
"${dnf[@]}" --repo="$copr_repo,fedora-cisco-openh264" --best install \
    e2fsprogs \
    'pixel6a-boot-support >= 1-6' \
    'pixel6a-runtime >= 1-5' \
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
# Stock firmware stays local and is not part of public Git.
if [[ -d $repo/firmware ]]; then
    cp -r -- "$repo/firmware/." "$root/usr/lib/firmware/"
fi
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

kernel_images=("$root"/usr/lib/modules/*/Image.lz4)
[[ ${#kernel_images[@]} == 1 && -f ${kernel_images[0]} && -s ${kernel_images[0]} ]] ||
    die 'Expected one Pixel 6a kernel image.'
kernel=${kernel_images[0]}
kernel_dir=${kernel%/*}
kernel_release=${kernel_dir##*/}
initramfs=$work/initramfs.img
boot_image=$pair/boot.img
if [[ -n $PIXEL6A_AUTHORIZED_KEYS ]]; then
    export PIXEL6A_SSH_HOST_KEY=$work/ssh_host_ed25519_key
    ssh-keygen -q -t ed25519 -N '' -f "$PIXEL6A_SSH_HOST_KEY"
    awk '{print "172.16.42.1", $1, $2}' "$PIXEL6A_SSH_HOST_KEY.pub" > "$pair/known_hosts"
    chmod 0600 "$pair/known_hosts"
fi
mkdir "$work/dracut-conf"
export DRACUT_INSTALL=/usr/lib/dracut/dracut-install
dracut --sysroot "$root" --tmpdir "$work" --conf "$repo/config/dracut.conf" \
    --confdir "$work/dracut-conf" --logfile "$work/dracut.log" \
    --no-hostonly --no-hostonly-cmdline --no-early-microcode --nostrip --lz4 \
    "$initramfs" "$kernel_release"

cmdline="$(< "$repo/config/boot.cmdline") root=PARTLABEL=userdata"
[[ -z $PIXEL6A_AUTHORIZED_KEYS ]] || cmdline+=' rd.debug'
mkbootimg --header_version 4 --os_version 17.0.0 --os_patch_level 2026-12 \
    --kernel "$kernel" --ramdisk "$initramfs" --cmdline "$cmdline" --output "$boot_image"
read -r salt _ < <(sha256sum "$boot_image")
avbtool add_hash_footer --image "$boot_image" --partition_name boot \
    --partition_size 67108864 --algorithm NONE --hash_algorithm sha256 --salt "$salt"
chmod 0600 "$boot_image"
install -D -m 0600 "$initramfs" "$root/boot/initramfs-$kernel_release.img"

umount --recursive "$root"
userdata_image=$pair/userdata.img
install -m 0600 /dev/null "$userdata_image"
truncate -s 3G "$userdata_image"
mkfs.ext4 -F -b 4096 -L fedora-root -d "$root" "$userdata_image"

# UID and GID 0 in the user namespace map to the host user.
chown 0:0 "$pair" "$pair/"*
published=$out/images.${work##*.}
mv --update=none-fail -T -- "$pair" "$published"
printf 'Built %s/boot.img and %s/userdata.img.\n' "$published" "$published"
