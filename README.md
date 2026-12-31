# Pixel 6a builder

Build Fedora 45 aarch64 images for Google Pixel 6a (`bluejay`).
Use a Fedora 45 build host. The build runs as your host user without
`sudo`. See [development details](docs/development.md#build-host) for
the required tools and host setup.

## Build

Run this command from the repository root:

```sh
make build
```

The build creates three files: `boot.img`, `userdata.img`, and
`vendor_boot.img`. Make skips existing images. Use `make -B build`
to rebuild all three.

You can also use **Actions → Build images → Run workflow** on GitHub.
Download the image artifact after both jobs pass. Extract it and check
the three files before flashing:

```sh
sha256sum --check SHA256SUMS
```

## Flash

Start with stock Android on an unlocked Pixel 6a. Flashing `userdata`
replaces all existing user data.

Power off the phone. Hold Power and Volume Down until the Fastboot
screen appears. Connect the phone to the host with USB.

Run these six checks:

```sh
fastboot devices
fastboot getvar product
fastboot getvar unlocked
fastboot getvar is-userspace
fastboot getvar current-slot
fastboot getvar max-download-size
```

Continue only if one phone is listed, `product` is `bluejay`,
`unlocked` is `yes`, and `is-userspace` is `no`.

Run the three image writes and the final reboot command:

```sh
fastboot -S 128M flash userdata userdata.img &&
fastboot flash vendor_boot_a vendor_boot.img &&
fastboot flash boot_a boot.img &&
fastboot --set-active=a reboot
```

The final command selects slot `a` and reboots. The commands stop if
a write fails. The initial `Invalid sparse file format at header magic`
message is expected for the raw userdata image.

## Check the device

Wait for Phosh. First boot can restart during SELinux relabeling.

- Check that the screen and touch work.
- Open Settings. Check the battery percentage.
- Connect to Wi-Fi.
- Change brightness. Play audio and test the volume keys.

See [driver checks](docs/driver-support.md) for device test results.
System sleep and Power wake work with the tested settings. Sleep power
still needs repair. One ten-minute USB-free sample gives about 1.06 W.
This is a coarse whole-cycle estimate. Automatic suspend remains disabled.
Partial driver support can affect this result. See the driver document for
the remaining power and wake checks.
See the [idle power investigation](docs/idle-power-investigation.md) for
the measured sleep state, retained hardware candidates, and commands.
See [development details](docs/development.md) for image settings,
individual builds, cleanup, SSH access, and debug commands.
