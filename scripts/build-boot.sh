#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
set -euo pipefail

repo=$1
root=$2
release=$3
work=$4
kernel=$root/usr/lib/modules/$release/Image.lz4
initramfs=$work/initramfs.img
image=$work/boot.img

test -s "$kernel"
install -d -m 0755 "$root/usr/lib/dracut/modules.d/95pixel6a" "$work/dracut-conf"
install -m 0644 "$repo/dracut/95pixel6a/"* "$root/usr/lib/dracut/modules.d/95pixel6a/"
export DRACUT_INSTALL=/usr/lib/dracut/dracut-install
if [[ $(uname -m) != aarch64 ]]; then
    export DRACUT_LDCONFIG=true
fi

modules='base bash systemd systemd-initrd systemd-journald systemd-udevd dracut-systemd pixel6a rootfs-block fs-lib selinux'
dracut --sysroot "$root" --tmpdir "$work" --conf "$repo/config/dracut.conf" \
    --confdir "$work/dracut-conf" --logfile "$work/dracut.log" --no-hostonly \
    --no-hostonly-cmdline --no-early-microcode --nostrip --lz4 --modules "$modules" \
    --add-drivers 'phy_exynos_ufs ufs_exynos sd_mod' "$initramfs" "$release"
lz4 -tq "$initramfs"

cmdline='console=tty0 rd.pixel6a.usb=ecm rd.shell=0 reboot=c root=PARTLABEL=userdata rootfstype=ext4 ro selinux=1 enforcing=0 rd.driver.blacklist=cpufreq_dt modprobe.blacklist=cpufreq_dt'
mkbootimg --header_version 4 --os_version 17.0.0 --os_patch_level 2026-12 \
    --kernel "$kernel" --ramdisk "$initramfs" --cmdline "$cmdline" --output "$image"
read -r salt _ < <(sha256sum "$image")
avbtool add_hash_footer --image "$image" --partition_name boot \
    --partition_size 67108864 --algorithm NONE --hash_algorithm sha256 --salt "$salt"
avbtool verify_image --image "$image"
unpack_bootimg --boot_img "$image" --out "$work/unpacked" > "$work/boot-info.txt"
grep -Fx 'boot image header version: 4' "$work/boot-info.txt"
grep -F 'root=PARTLABEL=userdata' "$work/boot-info.txt"
cmp "$kernel" "$work/unpacked/kernel"
cmp "$initramfs" "$work/unpacked/ramdisk"
install -D -m 0600 "$initramfs" "$root/boot/initramfs-$release.img"
