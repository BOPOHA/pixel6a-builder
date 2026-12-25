#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
set -euo pipefail

repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
source "$repo/scripts/root.sh"
enter_namespace "$@"
for name in boot userdata; do
    root=$repo/build/$name/root
    unmount_root
done
rm -rf -- "$repo/build"
rm -f -- "$repo/boot.img" "$repo/userdata.img" "$repo/vendor_boot.img" "$repo/known_hosts"
printf 'Removed the build files and root image outputs.\n'
