#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
set -euo pipefail

repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
source "$repo/scripts/root.sh"
enter_namespace "$@"
shopt -s nullglob
for root in "$repo/build/boot/root" "$repo/build/userdata/root" \
    "$repo"/out/.build.*/root "$repo"/out/.boot.*/root; do
    unmount_root
done
rm -rf -- "$repo/build" "$repo/out"
rm -f -- "$repo/boot.img" "$repo/userdata.img" "$repo/vendor_boot.img" "$repo/known_hosts"
printf 'Removed build/, out/, and image outputs.\n'
