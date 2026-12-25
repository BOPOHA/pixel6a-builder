#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
set -euo pipefail
umask 077

die() { printf '%s\n' "$*" >&2; exit 1; }

if [[ ( $# != 1 && $# != 3 ) || ! -s $1 ]]; then
    printf 'Usage: bash boot/check.sh BOOT_IMAGE [KERNEL_IMAGE INITRAMFS_IMAGE]\n' >&2
    exit 2
fi
for tool in avbtool unpack_bootimg lz4 od stat grep cmp; do
    command -v "$tool" >/dev/null || die "Install $tool on the build host."
done
boot=$(realpath -- "$1")
[[ $(stat -c %s -- "$boot") == 67108864 ]] || die 'The boot image must be 64 MiB.'
repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
work=$repo/build/check-boot
install -d -m 0700 "$work"
rm -rf -- "$work/unpacked"

avbtool verify_image --image "$boot"
avbtool info_image --image "$boot" > "$work/avb-info.txt"
grep -Eq '^Algorithm: +NONE$' "$work/avb-info.txt" || die 'Expected the NONE AVB algorithm.'
grep -Eq '^ +Partition Name: +boot$' "$work/avb-info.txt" || die 'Expected the boot AVB partition name.'
grep -Eq '^ +Hash Algorithm: +sha256$' "$work/avb-info.txt" || die 'Expected a SHA-256 AVB hash.'
unpack_bootimg --boot_img "$boot" --out "$work/unpacked" > "$work/boot-info.txt"
grep -Fxq 'boot image header version: 4' "$work/boot-info.txt" || die 'Expected boot header version 4.'
grep -Fxq 'os version: 17.0.0' "$work/boot-info.txt" || die 'Expected OS version 17.0.0.'
grep -Fxq 'os patch level: 2026-12' "$work/boot-info.txt" || die 'Expected OS patch level 2026-12.'
read -ra cmdline <<< "$(grep '^command line args:' "$work/boot-info.txt")"
reboot_args=()
root_args=()
for arg in "${cmdline[@]}"; do
    [[ $arg != reboot=* ]] || reboot_args+=("${arg#reboot=}")
    [[ $arg != root=* ]] || root_args+=("${arg#root=}")
done
[[ ${#reboot_args[@]} == 1 && ${reboot_args[0]} == w ]] ||
    die 'Use one reboot=w boot parameter for a normal restart.'
[[ ${#root_args[@]} == 1 && ${root_args[0]} == PARTLABEL=userdata ]] ||
    die 'Use one root=PARTLABEL=userdata boot parameter.'
for file in kernel ramdisk; do
    [[ -s $work/unpacked/$file ]] || die "The boot image has no $file data."
    magic=$(od -An -N4 -tx1 "$work/unpacked/$file")
    [[ ${magic// /} == 02214c18 ]] || die "The $file must use legacy LZ4 compression."
    lz4 -tq "$work/unpacked/$file"
done
if [[ $# == 3 ]]; then
    cmp -- "$2" "$work/unpacked/kernel"
    cmp -- "$3" "$work/unpacked/ramdisk"
fi
cat "$work/boot-info.txt"
printf 'Boot image checks passed for %s.\n' "$boot"
