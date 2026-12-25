#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
set -euo pipefail
umask 022

die() {
    printf '%s\n' "$*" >&2
    exit 1
}

[[ $# -le 1 ]] || die 'Usage: bash vendor-boot/build.sh [OUTPUT_DIRECTORY]'
dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
out=$(realpath -m -- "${1:-$dir/../out/vendor}")
for tool in cpio lz4 fdtget mkbootimg unpack_bootimg avbtool sha256sum; do
    command -v "$tool" >/dev/null || die "Install $tool on the build host."
done
[[ ! -e $out/vendor_boot.img ]] || die "The output image already exists: $out/vendor_boot.img"

(cd -- "$dir/dtb" && sha256sum --check SHA256SUMS)
for revision in a0 b0; do
    dtb=$dir/dtb/gs101-$revision.dtb
    [[ $(fdtget -t s "$dtb" / compatible) == google,gs101 ]] ||
        die "The GS101 DTB is invalid: $dtb"
    expected='9845000 0'
    [[ $revision == a0 ]] || expected='9845001 0'
    [[ $(fdtget -t x "$dtb" / soc_id) == "$expected" ]] ||
        die "The GS101 revision is incorrect: $dtb"
done

mkdir -p -m 0755 -- "$out"
work=$(mktemp -d "$out/.build.XXXXXXXX")
trap 'rm -rf -- "$work"' EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

# Keep the stock DTB order for the bootloader and its installed overlays.
cat -- "$dir/dtb/gs101-a0.dtb" "$dir/dtb/gs101-b0.dtb" > "$work/dtb"
cpio --quiet --reproducible -o -H newc < /dev/null > "$work/empty.cpio"
lz4 -lq "$work/empty.cpio" "$work/empty.lz4"

mkbootimg --header_version 4 --pagesize 2048 \
    --base 0x10000000 --kernel_offset 0x00008000 --ramdisk_offset 0x01000000 \
    --tags_offset 0x00000100 --dtb_offset 0x01f00000 \
    --dtb "$work/dtb" --vendor_ramdisk "$work/empty.lz4" \
    --vendor_cmdline 'clk_ignore_unused regulator_ignore_unused' \
    --vendor_boot "$work/vendor_boot.img"
read -r salt _ < <(sha256sum "$work/vendor_boot.img")
avbtool add_hash_footer --image "$work/vendor_boot.img" --partition_name vendor_boot \
    --partition_size 67108864 --algorithm NONE --hash_algorithm sha256 --salt "$salt"
avbtool verify_image --image "$work/vendor_boot.img"
unpack_bootimg --boot_img "$work/vendor_boot.img" --out "$work/check" > "$work/header.txt"
grep -Fxq 'vendor boot image header version: 4' "$work/header.txt"
grep -Fxq 'page size: 0x00000800' "$work/header.txt"
cmp -- "$work/dtb" "$work/check/dtb"
cmp -- "$work/empty.lz4" "$work/check/vendor_ramdisk00"
chmod 0600 "$work/vendor_boot.img"
mv --update=none-fail -T -- "$work/vendor_boot.img" "$out/vendor_boot.img"
printf 'Built %s/vendor_boot.img.\n' "$out"
