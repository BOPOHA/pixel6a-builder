#!/usr/bin/bash
# SPDX-License-Identifier: MIT
set -euo pipefail

die() { printf '%s\n' "$*" >&2; exit 1; }

udevadm settle --timeout=20 || die 'Wait for UFS device detection to complete.'
target=$(readlink -f /dev/disk/by-partlabel/userdata)
[[ -b $target && $target =~ ^/dev/sd[a-z]+[0-9]+$ ]] || die 'Find the Pixel 6a userdata partition.'
[[ $(blkid -c /dev/null -t PARTLABEL=userdata -o device) == "$target" ]] ||
    die 'Use exactly one partition with the userdata GPT label.'
[[ $(blkid -p -s TYPE -o value "$target") == ext4 && $(blkid -p -s LABEL -o value "$target") == fedora-root ]] ||
    die 'Userdata must contain an ext4 filesystem with the fedora-root label.'
[[ $(blockdev --getro "$target") == 1 ]] || die 'Keep userdata read-only until root verification passes.'

probe=$(mktemp -d /run/pixel6a-root.XXXXXXXX)
trap 'if mountpoint -q "$probe"; then umount "$probe"; fi; rmdir "$probe"' EXIT
# Prevent ext4 journal replay during verification.
mount -t ext4 -o ro,noload,nodev,nosuid,noexec "$target" "$probe"
[[ -f $probe/.pixel6a-fedora-root && ! -L $probe/.pixel6a-fedora-root ]] ||
    die 'Userdata must contain the Pixel 6a Fedora installation marker.'
umount "$probe"
rmdir "$probe"
trap - EXIT

blockdev --setrw "$target"
printf 'Verified Fedora userdata on %s.\n' "$target"
