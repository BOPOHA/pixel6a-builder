# Pixel 6a vendor boot image

Build the image as the host user:

```sh
make vendor
```

The output is `vendor_boot.img` at the repository root. The direct file
target is `make vendor_boot.img`. Make skips an existing image. Remove
it or use `make -B vendor` to rebuild it. `make vendor-boot` remains an
alias for `make vendor`.

Work files use the fixed `build/vendor/` path. `make clean` removes
these files and the image. It keeps old images under `out/`.

Install `cpio`, `lz4`, and `dtc` on Fedora. The `dtc` package supplies
`fdtget`. Install AOSP `mkbootimg`, `unpack_bootimg`, and `avbtool`.
The script needs no root access, mounts, phone connection, kernel build,
userdata image, or stock vendor image input.

The image uses header version 4, 2048-byte pages, and an empty vendor
ramdisk with legacy LZ4 compression. The load addresses are
`0x10008000`, `0x11000000`, `0x10000100`, and `0x11f00000` for the kernel,
ramdisk, tags, and DTB fields. The vendor command line is
`clk_ignore_unused regulator_ignore_unused`.

The AVB SHA256 footer uses algorithm `NONE` for the 64 MiB partition.
Use an unlocked Bluejay device. The script checks the input hashes,
DTB identifiers, output header, AVB hash, DTB data, and vendor ramdisk.
It publishes the image only after these checks. It does not flash the phone.

## DTB source and license

The two base DTBs come from the stock input used by the previous
`pixel6a-boot` builder:
`inputs/stock-vendor_boot.img`. They are kept unchanged and in the
original order: GS101 A0/A1, then GS101 B0. The original factory build
revision was not recorded. `dtb/SHA256SUMS` records the file hashes.
The combined DTB SHA256 is
`99a4a9cdd575a4ece74b5f7002d2a211dcacdf2a45ea6214f487f5933fecec88`.

The base DTBs let the bootloader apply the installed stock DTBO.
The Fedora kernel then changes to its embedded Fedora DTB. Keep these
base DTBs separate from the Fedora kernel DTB. No stock vendor ramdisk,
firmware files, credentials, or device calibration records are included.

Google's GS101 Device Tree source uses `GPL-2.0-only`:

- [GS101 A0/A1 source](https://android.googlesource.com/kernel/devices/google/gs101/+/refs/tags/android-16.0.0_r0.9/dts/gs101-a0.dts)
- [GS101 B0 source](https://android.googlesource.com/kernel/devices/google/gs101/+/refs/tags/android-16.0.0_r0.9/dts/gs101-b0.dts)
- [GS101 common source](https://android.googlesource.com/kernel/devices/google/gs101/+/refs/tags/android-16.0.0_r0.9/dts/gs101.dtsi)

The common source states `Copyright 2019 Google LLC`. The revision
sources state `Copyright 2020 Google LLC`. These references identify
the source family and its license. They do not identify the exact
factory build used for the included binaries.

The DTBs and their expanded DTS sources use `GPL-2.0-only`.
See [the license text](dtb/COPYING). The repository MIT license covers
the build script and this documentation.

The adjacent `.dts` files were expanded from the included DTBs with
`dtc -I dtb -O dts`. They contain the complete tree properties.
To rebuild one DTB from this source:

```sh
dtc -q -I dts -O dtb -o /tmp/gs101-a0.dtb vendor-boot/dtb/gs101-a0.dts
```

Rebuilt DTBs can use a different property-name string layout.
Their sorted DTS output matches the original trees. The image builder
uses the original binaries to keep the stock bytes unchanged.
