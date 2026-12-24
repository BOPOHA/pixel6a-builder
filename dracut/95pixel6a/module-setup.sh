#!/usr/bin/env bash
# SPDX-License-Identifier: MIT

check() {
    require_binaries ip bash
}

depends() {
    echo 'systemd-initrd systemd-udevd'
}

install() {
    inst_multiple ip bash mount umount mountpoint readlink blkid blockdev grep \
        mktemp rmdir udevadm mkdir sleep ln
    command install -D -m 0755 "$moddir/usb-gadget.sh" "$initdir/usr/libexec/pixel6a-usb"
    inst_simple "$moddir/verify-root.sh" /usr/libexec/pixel6a-verify-root
    for unit in pixel6a-usb.service pixel6a-verify-root.service; do
        inst_simple "$moddir/$unit" "$systemdsystemunitdir/$unit"
    done
    mkdir -p "$initdir$systemdsystemunitdir/initrd.target.wants"
    ln -s ../pixel6a-usb.service "$initdir$systemdsystemunitdir/initrd.target.wants/"
    for unit in sysroot.mount 'systemd-fsck@.service'; do
        inst_simple "$moddir/verify-root.conf" "/etc/systemd/system/$unit.d/50-pixel6a-verify-root.conf"
    done
    mkdir -p "$initdir/etc/udev/rules.d"
    printf '%s\n' \
        'ACTION=="add", SUBSYSTEM=="block", KERNEL=="sd*", ENV{UDISKS_IGNORE}="1"' \
        'ACTION=="add", SUBSYSTEM=="block", KERNEL=="sd*", ENV{DEVTYPE}=="partition", RUN+="/usr/bin/blockdev --setro /dev/%k"' \
        > "$initdir/etc/udev/rules.d/99-pixel6a-storage-readonly.rules"
}
