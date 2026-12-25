# Pixel 6a builder

Use a Fedora 45 host with DNF5, Internet access, Git, and Make.
A host administrator must install any missing build packages.

```sh
dnf5 --repo=fedora,updates install \
    android-tools \
    binutils \
    cpio \
    dracut \
    e2fsprogs \
    kmod \
    lz4 \
    openssh-clients \
    rpm \
    shadow-utils \
    util-linux
```

Clone this repository. Run the build as your host user.
The script uses `unshare`, `newuidmap`, and `newgidmap`.
It maps the host user to UID and GID 0 in a private user namespace.
The host user needs at least 65535 subordinate UIDs and GIDs.
The first ranges in `/etc/subuid` and `/etc/subgid` supply these IDs.
The script checks that both mappings cover IDs 0 through 65535.
The build does not need `sudo` or container storage.

```sh
make build
```

The boot parameters and `fstab` use `PARTLABEL=userdata`.
This is the name of the existing GPT partition on the phone.
No filesystem UUID or device-specific partition UUID is needed.

To check the namespace and ID mappings, run:

```sh
unshare --user --mount --pid --fork --kill-child --forward-signals \
    --map-auto --map-root-user -- \
    bash -c 'id; cat /proc/self/uid_map /proc/self/gid_map'
```

The old Podman entry used the host storage configuration.
On this host, `/etc/containers/storage.conf` selects
`/run/containers/storage` and `/var/lib/containers/storage`.
The Podman database also selects `/run/libpod` for temporary files.
`XDG_RUNTIME_DIR` does not override these paths.
The `unshare` entry avoids this storage configuration.

The image uses Fedora 45. DNF skips signature
checks for the first transaction, which installs the Fedora signing
keys and their dependencies. The later transactions check signatures.
The builder uses `dnf5 copr enable` in the image root to add
`vorona/pixel6a-copr` for Fedora 45 aarch64.
DNF installs the signed driver RPMs, their matching `kernel-pixel6a` RPM,
and the Fedora desktop packages in one transaction.
The transaction also enables `fedora-cisco-openh264` for the full OpenH264 codec.
The boot image uses the kernel from the COPR package.

The image installs `pixel6a-boot-support >= 1-6` and
`pixel6a-runtime >= 1-6` with their signed driver dependencies.
The runtime supplies protected battery, CPU, audio, radio, display, and
GPU startup. It also supplies NFC, camera GPIO, media keys, and display
wake helpers. Its source-built helper modules require the exact kernel ABI.
The MFC and GStreamer packages supply H.264 decoding and a Video Player
seek fix. The builder enables these startup services.

The session runs as UID 1000. It selects GLES2 and private Mesa after the
GPU check passes. Otherwise, it selects Pixman. Settings uses the Cairo
GTK renderer. The user confirmed native screen output and brightness.
See [driver checks](docs/driver-support.md) for results and open tests.

The cloud build needs no local firmware files. At first boot,
`pixel6a-firmware.service` reads the retained stock vendor image through
`PARTLABEL=super`. It installs the required files under `/usr/lib/firmware/`.
The ES21 Wi-Fi name and two Bluetooth names are symlinks.
The service runs before udev coldplug. Hardware startup requires this service.
The RPM blocks automatic loading of firmware-dependent modules.
The initramfs omits those modules. Runtime services load them explicitly.

The completion stamp skips extraction on later boots. The temporary vendor
image stays under `/run` and is removed after extraction. The service reads
super without mounting or changing it. Factory calibration stays on the
phone. Audio reads `persist` with `ro,noload`. AOC loads once per boot.
Speakers remain muted after normal startup.

Runtime release 1-6 adds stock firmware extraction. Its COPR build and
device tests are pending.
The retained stock vendor image must contain all nine required files.
The current extractor supports an ext vendor filesystem and validated
linear AOSP partition metadata. See [runtime packages](docs/runtime-packages.md)
for paths and test details. Git and COPR contain extraction code only.

The build host or CI runner must permit temporary mounts in the Fedora
root directory. A build without host root access also needs user namespaces.
On x86_64, enable QEMU binfmt for aarch64.

The builder copies the files in `system-config/` into the Fedora image.
Build commands use the built-in `C` locale because the new image root can lack locale files.
The files in `config/` set the initramfs and boot parameters.
Normal restarts use `reboot=w`. The boot repository keeps `reboot=c`
in a separate cold-reset test image.
The dracut command forces a generic initramfs with legacy LZ4 compression.
It disables host-only settings, early microcode, and stripping.
These command options override Fedora's dracut defaults.
The user has UID 1000 and belongs to the `audio`, `video`, `render`, and `input` groups.
Settings launchers come from `/etc/skel`. `useradd` gives the user ownership
of these files. Dconf defaults start Phosh unlocked and disable idle suspend.
The image also loads the touchscreen module and supplies Wi-Fi interface names,
ALSA UCM profiles, WirePlumber settings, and muted audio defaults.
The UCM speaker path requires the runtime calibration marker.
ALSA restore services and their udev rule are disabled.
The enabled runtime services check protection firmware and calibration before speaker output.
Systemd uses `/usr/lib/clock-epoch` to set the initial minimum clock value.
The builder enables SSH and Chrony with the Fedora unit files.
The Fedora SSH service starts after Fedora mounts the root filesystem.
At first use, the phone shows a password dialog for `pixel6a`.
Enter the same password twice. Use at least nine characters.
Fedora can reject a weak password. Use Settings to change the password later.
The service retains an existing password and runs the dialog as UID 1000.
Cancel leaves the account locked. Restart the phone to try again.
This option keeps automatic login and the current debug lock settings.
`system-config/root/.ssh/authorized_keys` is empty by default.
Add your SSH public key to this file before the image build to permit root SSH access.
The boot repository's RAM recovery timer and watchdog tests
are not included in this builder.
USB networking starts in the initramfs and continues after boot.
NetworkManager keeps the phone address at `172.16.42.1/24` without a default route.
Set the host USB interface to `172.16.42.2/24` without a gateway.
Set `rd.pixel6a.usb=rndis` or `rd.pixel6a.usb=off` in `config/boot.cmdline`
to change the default ECM mode.
The RPM checks for one UFS partition with `PARTLABEL=userdata`, ext4,
and the Fedora marker.
It does not use the filesystem label for root verification.
The package README contains the USB setup and root check instructions.
The builder disables `phrog.service` and selects `greetd.service` as the display manager.
The image requests SELinux relabeling on first boot.
`config/boot.cmdline` sets `enforcing=0`.
`system-config/etc/selinux/config` sets `SELINUX=permissive`.
These settings let the relabel service start before enforcement.
Wait for relabeling and the automatic restart. No manual label command is needed.

See [runtime packages](docs/runtime-packages.md) for package ownership.
The builder does not read a private runtime archive or copy native binary helpers.

Cleanup removes the temporary build files after recursive unmount succeeds.
If cleanup fails, run the printed command from the host shell.
It creates a user namespace with the same ID mappings.

Each successful full build writes these files to a new `out/images.*` directory.

- `boot.img` contains the kernel and initramfs. It uses `root=PARTLABEL=userdata`
  for the phone's existing `userdata` partition.
- `userdata.img` is a 3 GiB ext4 filesystem with Fedora 45, Phosh,
  the Pixel 6a driver RPMs, and the same initramfs. Its `fstab` uses `PARTLABEL=userdata`.
  On first boot, `x-systemd.growfs` expands it to fill the partition.
  The build fails if the installed files do not fit in 3 GiB.

Run the separate boot image checks before device tests:

```sh
make check-boot BOOT_IMAGE=out/images.EXAMPLE/boot.img
```

The checks verify the AVB hash, boot header, OS fields, `reboot=w`, `root=PARTLABEL=userdata`,
and legacy LZ4 data.
They do not prove that the phone can boot the image.
To compare the packed data with the build inputs, run
`bash check-boot.sh BOOT_IMAGE KERNEL_IMAGE INITRAMFS_IMAGE`.
Older images can contain a Zstd initramfs if the host had no `lz4` command.
The builder now requires `lz4` to prevent this compression change.

To build only `boot.img` from an existing Fedora userdata image, run:

```sh
make boot USERDATA_IMAGE=out/images.EXAMPLE/userdata.img
```

`build-boot.sh` reads `/usr` and `/etc` into a temporary root directory.
It updates `pixel6a-boot-support` from COPR and builds a new initramfs.
It uses the kernel from the userdata image and the current files in `config/`.
The boot parameters use `root=PARTLABEL=userdata`.
The output is a new `out/images.*/boot.img`. The input userdata image is unchanged.
This build uses the same rootless ID mappings as the full build.
It skips the desktop installation and ext4 image creation.
Flash only the new boot image into the current slot. Keep the existing Fedora userdata
and a compatible Fedora vendor boot image.

To enable SSH in the initramfs, put your public key in
`system-config/root/.ssh/authorized_keys` before either build.
An empty file disables initramfs SSH.
The builder creates an Ed25519 host key and adds `rd.debug` to the boot parameters.
It writes `known_hosts` beside the new boot image.
SSH accepts root public key authentication only. It stops before the root switch.
The RPM supplies the server, its helpers, and diagnostic commands.
The boot-only build uses the current key file from this repository.
It does not change the keys or packages in the existing userdata image.

After the phone starts USB networking, connect with:

```sh
ssh -o UserKnownHostsFile=out/images.EXAMPLE/known_hosts \
    -o StrictHostKeyChecking=yes root@172.16.42.1
```

The host USB interface must have `172.16.42.2/24`, with no gateway.
In the initramfs SSH session, run:

```sh
cat /proc/cmdline
systemctl --failed --no-pager
journalctl -b --no-pager -u pixel6a-usb.service -u pixel6a-verify-root.service -u sysroot.mount
dmesg
lsblk -o NAME,SIZE,FSTYPE,PARTLABEL,RO,MOUNTPOINTS
```

If USB does not appear, SSH cannot diagnose that earlier failure.
Check the kernel and the vendor boot image in that case.

To test USB and SSH without mounting userdata, build an initramfs rescue image:

```sh
BOOT_ARGS='rd.systemd.unit=rescue.target rd.systemd.wants=pixel6a-sshd.service rd.break=pre-mount' \
    make boot USERDATA_IMAGE=out/images.EXAMPLE/userdata.img
```

This image stays in the initramfs. Use `fastboot boot` for this diagnostic test.
Return to Fastboot mode to start another image.

The `vendor_boot` partition contains device DTBs, vendor boot parameters,
and a vendor ramdisk. A stock device can need a matching `vendor_boot.img`
to start the Fedora kernel.
The separate [vendor boot builder](vendor-boot/README.md) uses the included
stock GS101 base DTBs and an empty vendor ramdisk. It checks the completed
image before publication. The DTBs include their expanded DTS sources and
GPL-2.0-only license text. The builder needs no stock image input.

```sh
make vendor-boot
```

The output is `out/vendor/vendor_boot.img`. This build runs without root
access and does not build the kernel or userdata image.

To flash the image pair, use an unlocked Pixel 6a in bootloader Fastboot mode.
Power off the phone. Hold Volume Down and Power, then connect USB.
The current slot must already contain a compatible Fedora `vendor_boot.img`.

Check the device before flashing:

```sh
fastboot devices
fastboot getvar product
fastboot getvar unlocked
fastboot getvar is-userspace
fastboot getvar current-slot
```

The expected values are `bluejay`, `yes`, `no`, and slot `a` or `b`.
Flashing `userdata.img` deletes the existing data in `userdata`.
Use both images from the same build directory.
From the repository root, replace `EXAMPLE` with your build directory name:
The example uses slot `a`. If `current-slot` is `b`, use `boot_b` in place of `boot_a`.

```sh
cd out/images.EXAMPLE
fastboot -S 128M flash userdata userdata.img &&
fastboot flash boot_a boot.img &&
fastboot reboot
```

Use 128 MiB transfer chunks. This size passed the device flash test.
The bootloader rejected a 256 MiB chunk with `unsupported image size`.
The initial `Invalid sparse file format at header magic` message is expected
for the raw ext4 image. Fastboot then sends sparse chunks.
If a transfer fails, keep the phone in Fastboot mode and repeat the command block.
Wait for SELinux relabeling and the automatic restart on first boot.
