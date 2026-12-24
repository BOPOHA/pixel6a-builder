#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
set -euo pipefail

if [[ $# != 2 || -z $1 || -z $2 ]]; then
    printf 'Usage: bash build-vendor-boot.sh STOCK_VENDOR_BOOT_IMAGE OUTPUT_DIRECTORY\n' >&2
    exit 2
fi

# TODO: Check a verified stock Bluejay vendor boot image and keep its DTBs.
# TODO: Create an empty cpio vendor ramdisk with legacy LZ4 compression.
# TODO: Use mkbootimg header version 4 and the Bluejay vendor boot parameters.
# TODO: Add an AVB hash footer for the 64 MiB vendor_boot partition.
# TODO: Verify the AVB hash, DTBs, and vendor ramdisk before output publication.
# TODO: Build as the host user without mounts or root access.
printf 'Vendor boot image creation is not implemented.\n' >&2
printf 'The planned builder needs a verified stock Bluejay vendor_boot.img.\n' >&2
printf 'No output files were created.\n' >&2
exit 2
