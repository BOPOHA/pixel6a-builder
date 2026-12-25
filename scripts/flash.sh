#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
set -euo pipefail

die() { printf '%s\n' "$*" >&2; exit 1; }

repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
[[ $# == 0 ]] || die 'Usage: bash scripts/flash.sh'
for tool in fastboot blkid avbtool; do
    command -v "$tool" >/dev/null || die "Install $tool on the host."
done
for image in userdata.img boot.img vendor_boot.img; do
    [[ -s $repo/$image ]] || die "Missing image: $repo/$image. Run make build."
done
[[ $(blkid -p -s TYPE -o value "$repo/userdata.img") == ext4 ]] || die 'Use an ext4 userdata image.'
bash "$repo/boot/check.sh" "$repo/boot.img"
[[ $(stat -Lc %s -- "$repo/vendor_boot.img") == 67108864 ]] || die 'The vendor boot image must be 64 MiB.'
avbtool verify_image --image "$repo/vendor_boot.img"
vendor_info=$(avbtool info_image --image "$repo/vendor_boot.img")
grep -Eq '^ +Partition Name: +vendor_boot$' <<< "$vendor_info" || die 'Expected the vendor_boot AVB partition name.'

device_output=$(fastboot devices) || die 'Cannot list Fastboot devices.'
mapfile -t devices < <(awk '$2 == "fastboot" { print $1 }' <<< "$device_output")
serial=${FASTBOOT_SERIAL:-}
if [[ -n $serial ]]; then
    found=false
    for device in "${devices[@]}"; do
        [[ $device != "$serial" ]] || found=true
    done
    $found || die 'The selected Fastboot device is not connected.'
else
    [[ ${#devices[@]} == 1 ]] || die 'Connect one Fastboot device, or set FASTBOOT_SERIAL.'
    serial=${devices[0]}
fi
fastboot=(fastboot -s "$serial")
getvar() {
    local response
    response=$("${fastboot[@]}" getvar "$1" 2>&1) || die "Cannot read Fastboot variable: $1"
    sed -nE "s/^(\\(bootloader\\)[[:space:]]*)?$1:[[:space:]]*([^[:space:]]+).*$/\\2/p" <<< "$response"
}
[[ $(getvar product) == bluejay ]] || die 'Use a Pixel 6a Bluejay device.'
[[ $(getvar unlocked) == yes ]] || die 'Use an unlocked device.'
[[ $(getvar is-userspace) == no ]] || die 'Use bootloader Fastboot mode.'

printf 'Flashing userdata and slot a on %s.\n' "$serial"
"${fastboot[@]}" -S 128M flash userdata "$repo/userdata.img"
"${fastboot[@]}" flash vendor_boot_a "$repo/vendor_boot.img"
"${fastboot[@]}" flash boot_a "$repo/boot.img"
"${fastboot[@]}" set_active a
"${fastboot[@]}" reboot
