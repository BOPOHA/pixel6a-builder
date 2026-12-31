# Development

Use [README.md](../README.md) for the short build and flash instructions.
This document describes the build host, image contents, and debug tools.

## Build host

Use a Fedora 45 host with DNF5, Internet access, Git, and Make.
A host administrator must install any missing build packages.

```sh
dnf5 --repo=fedora,updates install \
    android-tools \
    binutils \
    cpio \
    diffutils \
    dracut \
    dtc \
    e2fsprogs \
    gawk \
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

The build host or CI runner must permit temporary mounts in the Fedora
root directory. A build without host root access also needs user namespaces.
On x86_64, enable QEMU binfmt for aarch64.

## GitHub Actions

[Build images](../.github/workflows/build-images.yml) runs on each push,
pull request, and manual request. It uses the latest available official
action releases as of 26 December 2026: Checkout `v7.0.1` and
Upload Artifact `v7.0.2`. Each action is pinned to its full commit hash.

The build uses the native ARM64 `ubuntu-26.04-arm` runner and a fresh
Fedora 45 container. Container setup installs the current Fedora 45
tools. It creates a normal build user with the runner user IDs and
65536 subordinate UIDs and GIDs. A namespace check prints the UID and
GID maps before `make build` starts. The image scripts run as this user.

The container needs `--privileged` for temporary mounts and user
namespaces. On this temporary runner, the workflow permits user namespaces
on the Ubuntu host before starting Docker. Docker can hide the AppArmor
setting from the container. This setup changes only the temporary CI host.
The container uses setuid `newuidmap` and `newgidmap` helpers. The build
user uses them to create the subordinate ID mappings.
The image scripts still use `unshare` and need no `sudo` or Podman storage.
The workflow uses no QEMU, package cache, or local firmware files.
DNF selects the current signed Fedora 45 and COPR packages.

The artifact contains only `boot.img`, `userdata.img`, `vendor_boot.img`,
and `SHA256SUMS`. GitHub retains it for seven days. A second job downloads
the artifact ZIP from GitHub. It checks the ZIP against the SHA-256 digest
from Upload Artifact, then checks all three image hashes. A checksum
error fails the workflow. The job summary shows the download link and
hashes. The ZIP digest and the individual image hashes are different.

After you extract the downloaded artifact, run:

```sh
sha256sum --check --strict SHA256SUMS
```

## Make targets and work paths

The image builders use separate folders:

| Folder | Function |
| --- | --- |
| [userdata](../userdata/README.md) | Prepare the Fedora root and create `userdata.img`. |
| [boot](../boot/README.md) | Build and check `boot.img`. Keep the boot parameters and dracut configuration. |
| [vendor-boot](../vendor-boot/README.md) | Build `vendor_boot.img` from the included stock base DTBs. |

`make` and `make build` build `userdata.img`, `boot.img`, and
`vendor_boot.img` at the repository root. Each image is a real Make file
target. An existing image is skipped, even after source files change.
The builders use fixed work paths under `build/`. They do not create
random image output directories. Dracut manages its own scratch files
inside the fixed boot work path.

```sh
make userdata
make boot
make vendor
make boot.img
```

To rebuild an existing image, remove it or force its target:

```sh
make -B boot
```

To remove the three images and their build files:

```sh
make clean
```

Cleanup also removes previous images under `out/`. The root `build.sh` is a
compatibility entry for `make build`. The Makefile owns build selection.

## Fedora roots and kernel selection

Both RPM builders use `scripts/root.sh` for the namespace, fresh mounts,
Fedora signing keys, and COPR setup. Boot installs a small Fedora root
with `pixel6a-boot-support` and the COPR kernel. Userdata installs the
same kernel package with the runtime and desktop. Runtime dependencies
select boot support, the audio stack, the decoder, and Phosh GDK. Boot does not need
userdata as an input.

`KERNEL_PACKAGE` selects the kernel package for both builders. Its default
is `kernel-pixel6a >= 7.3.0-24`. To use a fixed COPR release, set a full package name:

```sh
make KERNEL_PACKAGE=kernel-pixel6a-7.3.0-24.fc45.aarch64
```

Use a kernel release supported by the runtime driver packages. A new boot
kernel must match the modules in the flashed userdata image. Changing a
Make variable does not rebuild an existing image. Remove that image or
use `make -B` when you change the kernel package.

## Root verification and user namespaces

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

## RPM packages

The image uses Fedora 45. DNF skips signature
checks for the first transaction, which installs the Fedora signing
keys and their dependencies. The later transactions check signatures.
The builder uses `dnf5 copr enable` in the image root to add
`vorona/pixel6a-copr` for Fedora 45 aarch64.
DNF installs the signed driver RPMs, their matching `kernel-pixel6a` RPM,
and the Fedora desktop packages in one transaction.
The transaction also enables `fedora-cisco-openh264` for the full OpenH264 codec.
The boot image uses the kernel from the COPR package.

The current COPR kernel ABI is `7.3.0-pixel6a.fc45.aarch64`.
Kernel and driver RPMs use version `7.3.0`. Boot support uses `1.0-2.fc45`.
Runtime uses `1.0-36.fc45`. Runtime modules use `1.0-2.fc45`.
Driver names have no kernel generation suffix.
After this update, run `make -B build`. Build boot and userdata together
so their kernel modules match. Existing image targets
do not rebuild when package versions change.

The image installs `pixel6a-runtime >= 1.0-54`. Its dependencies include
`pixel6a-boot-support >= 1.0-2` and the signed driver packages.
The runtime supplies protected battery, CPU, audio, radio, display, and
GPU startup. It also supplies NFC, camera GPIO, media keys, and display
wake helpers. Its source-built helper modules require the exact kernel ABI.
Runtime release 31 starts the checked RTC interface with RTC release 3.
It advances boot time from RTC and synchronizes hardware UTC after NTP.
Runtime release 32 requires GNSS release 6 for both SSI length checks.
RTC release 4 passes checked wake alarms. Satellite reception remains open.
Runtime release 11 starts the modem on kernel release 8. It prepares stock
inputs, starts the file service, boots the CP, and starts SIT ModemManager.
Carrier files and private NV state stay on the phone. Stock partitions stay
read-only. The image creates no carrier-specific profile. LTE DNS and HTTPS
checks pass. SMS sending and reception pass. Native call speech, volume,
ringtone, and vibration pass. IMS/VoLTE, 2G packet service, and long-term
operation remain open. The phone profile uses manual connection and metered data.
The MFC and GStreamer packages supply H.264 decoding and a Video Player
seek fix. The builder applies the RPM service presets.
Hardware configuration is owned by COPR. See
[configuration ownership](runtime-packages.md#configuration-ownership)
for paths and the required COPR builds.

The default session runs as UID 1000. The runtime owns its account settings
in `/etc/pixel6a/session.conf`. The builder uses these settings for user
creation and automatic login. See [session and media settings](runtime-packages.md#session-and-media-settings).
The session selects GLES2 and private Mesa after the
GPU check passes. Otherwise, it selects Pixman. Settings uses the Cairo
GTK renderer. The user confirmed native screen output and brightness.
See [driver checks](driver-support.md) for results and open tests.

Userdata includes GNOME Camera from the Fedora `snapshot` package.
It includes `libcamera-gstreamer` and `pipewire-plugin-libcamera` for
camera access through GStreamer and PipeWire.
`xdg-desktop-portal-gtk` supplies the GTK backend and requires the main
desktop portal. Camera uses its camera access interface.
Camera release 15 requires kernel 19 and the private `pixel6a-libcamera`
package. COPR owns the sensor drivers, CSI settings, test scripts, library
patch, and PipeWire and WirePlumber service settings. The private library
supports `gs101-csis` and software image processing. It uses the tested
full sensor modes and scales preview frames in software.

All three sensors pass continuous full-size RAW capture and 640 by 480
RGB preview tests. Front IMX355 and rear wide-angle IMX386 use sensor
color bars. Main rear IMX363 uses scene data with its pattern disabled.
Its pattern causes a receiver height mismatch. Memory fault and buffer
checks remain active. Tests restore supplies, pins, controllers, and all
56 saved CSI context values.

The normal user can receive GStreamer preview frames. The camera portal
detects the temporary capture device. Automatic sensor power control,
automatic Camera app discovery, autofocus, image color, exposure, and
camera sleep power remain open. Controlled Camera app JPEG capture and
decode pass on all three sensors after monitor restart. No sensor starts automatically.

Run the bounded camera tests after protected startup:

```sh
python3 /usr/libexec/pixel6a/camera-stream-test.py imx355
python3 /usr/libexec/pixel6a/camera-stream-test.py imx386
python3 /usr/libexec/pixel6a/camera-stream-test.py imx363
```

Runtime 38 creates standard user directories at desktop startup with
`xdg-user-dirs-update`. This supplies the XDG Pictures path for Camera.
It preserves existing user choices. Runtime 38 requires GNSS 8. The BBD decoder keeps frame state across SSI
reads. It checks CRC and processes an ACK before the version reply.
The bounded startup test returns the BCM47765 ASIC and ROM versions.
No firmware is uploaded. The normal boot check remains a short SSI test.
Full Linux GNSS support, GPS service integration, and a satellite fix
remain open. Run the separate startup test with:

```sh
/usr/libexec/pixel6a/gnss-check.sh --startup
```

## Charge policy checks

Runtime release 33 checks battery presence, health, voltage, capacity, and
temperature on every timer run. Invalid or unreadable values select charge
inhibit. Charging stops at 80 percent and restarts at 78 percent. At
79 percent, the selected state is kept. Kernel charger protection and
factory calibration remain active.

Run these commands from a root terminal on the phone:

```sh
/usr/libexec/pixel6a/charge-policy status
systemctl status pixel6a-charge-policy.timer --no-pager
journalctl -b -u pixel6a-charge-policy --no-pager
```

The status command reads the current values. It does not change the charge
control. The timer log shows the readings and selected charge behaviour.
Signed runtime build 11609055 passed 79 tests. Normal reboot and four
automatic timer runs passed. Physical charge current, USB removal, and
temperature threshold tests remain open.

## Firmware and boot confirmation

The cloud build needs no local firmware files. At first boot,
`pixel6a-firmware.service` reads the retained stock vendor image through
`PARTLABEL=super`. It installs the required files under `/usr/lib/firmware/`.
The ES21 Wi-Fi name and two Bluetooth names are symlinks.
The service runs before udev coldplug in the root filesystem. Hardware
startup requires this service.
Boot support generates the root blacklist and initramfs exclusions from
one module list. Runtime services load these modules explicitly.

The completion stamp skips extraction on later boots. The temporary vendor
image stays under `/run` and is removed after extraction. The service reads
super without mounting or changing it. Factory calibration stays on the
phone. Audio reads `persist` with `ro,noload`. AOC loads once per boot.
Speaker output requires factory calibration and protection firmware.
The runtime restores saved audio settings after these checks.

Runtime release 1-7 handles a kernel without Android bootconfig.
It uses the supplied Android slot when available. Otherwise, it selects
checked retained `vendor_a`, then tries `vendor_b`.
Extraction from `vendor_a` passed on the phone.
The earlier signed runtime RPM passed these tests.
During a boot test, extraction finished before static module loading and
udev coldplug. All runtime services passed.

Runtime release 1-9 adds `pixel6a-boot-success.service`. After the desktop
and protected hardware start, it confirms the active installed boot slot.
It checks the userdata root, the desktop session, and the installed boot
kernel. It changes only the success bit in the checked Pixel `devinfo`
record. It verifies the full record and restores the read-only state.
All three image writes and a normal reboot passed on 25 December 2026.
First-boot relabeling finished. Slot `a` stayed confirmed after reboot.
Runtime `1.0-4` adds the GNSS startup check. Its
[COPR build 11600767](https://copr.fedorainfracloud.org/coprs/build/11600767)
passed. With kernel release 4 installed in `boot_a`, the check passed at
startup and after a normal reboot. No system services failed. The check
restores power and GPIO state and removes its test modules. GNSS firmware
startup and a satellite fix remain open. The older device results above
apply to the earlier runtime release.
The retained stock vendor image must contain all nine required files.
The current extractor supports an ext vendor filesystem and validated
linear AOSP partition metadata. See [runtime packages](runtime-packages.md)
for paths and test details. Git and COPR contain extraction code only.

## Image configuration

The builder copies the files in `system-config/` into the Fedora image.
Build commands use the built-in `C` locale because the new image root can lack locale files.
The files in `boot/` set the initramfs and boot parameters.
Normal restarts use `reboot=w`. The boot repository keeps `reboot=c`
in a separate cold-reset test image.
The dracut command forces a generic initramfs with legacy LZ4 compression.
It disables host-only settings, early microcode, and stripping.
These command options override Fedora's dracut defaults.
The configured user belongs to the `audio`, `video`, `render`, and `input` groups.
The image installs `cracklib-dicts` for password dictionary checks.
App launchers come from the desktop RPMs. The builder starts Phosh unlocked
and disables idle suspend. Runtime supplies the display size and scale.
It also enables the Phosh Suspend button for manual use. Fedora supplies
the dconf profile. The builder updates dconf after copying image settings.
The runtime RPM loads the touchscreen module and supplies Wi-Fi interface names,
ALSA UCM profiles, WirePlumber settings, and protected audio defaults.
The UCM speaker path requires the runtime calibration marker.
ALSA restore services and their udev rule are disabled.
The enabled runtime services check protection firmware and calibration before speaker output.
Systemd uses `/usr/lib/clock-epoch` to set the initial minimum clock value.
Runtime `1.0-26` and later update this timestamp after a verified runtime upgrade.
The Wi-Fi RPM verification needs a clock value after its signature time.
The builder enables SSH and Chrony with the Fedora unit files.
The Fedora SSH service starts after Fedora mounts the root filesystem.
### User password

Set the `pixel6a` password from root SSH:

```sh
ssh root@172.16.42.1
passwd pixel6a
```

After you set the password, use `passwd` in the user terminal to change it.
The desktop uses automatic login and the current debug lock settings.
`system-config/root/.ssh/authorized_keys` is empty by default.
Add your SSH public key to this file before the image build to permit root SSH access.
The boot repository's RAM recovery timer and watchdog tests
are not included in this builder.
### USB networking

USB networking starts in the initramfs and continues after boot.
NetworkManager keeps the phone address at `172.16.42.1/24` without a default route.
Set the host USB interface to `172.16.42.2/24` without a gateway.
Set `rd.pixel6a.usb=rndis` or `rd.pixel6a.usb=off` in `boot/boot.cmdline`
to change the default ECM mode.
The RPM checks for one UFS partition with `PARTLABEL=userdata`, ext4,
and the Fedora marker.
It does not use the filesystem label for root verification.
The package README contains the USB setup and root check instructions.
### Display manager and SELinux

The builder disables `phrog.service` and selects `greetd.service` as the display manager.
The image requests SELinux relabeling on first boot.
`boot/boot.cmdline` sets `enforcing=0`.
`system-config/etc/selinux/config` sets `SELINUX=permissive`.
These settings let the relabel service start before enforcement.
Wait for relabeling and the automatic restart. No manual label command is needed.

See [runtime packages](runtime-packages.md) for package ownership.
The builder does not read a private runtime archive or copy native binary helpers.

## Cleanup

Each builder unmounts its root before publishing an image. On failure,
the build root stays under `build/` for inspection. If unmount fails, run
the printed namespace command from the host shell. `make clean` removes
build files only after current and old build roots are unmounted.

## Image contents

The root image outputs are:

- `boot.img`: COPR kernel and initramfs with `root=PARTLABEL=userdata`.
- `userdata.img`: 3 GiB ext4 filesystem with Fedora 45, Phosh, and the
  Pixel 6a runtime and driver RPMs. On first boot, `x-systemd.growfs`
  expands the filesystem to fill the userdata partition. The build fails
  if the installed files do not fit in 3 GiB.
- `vendor_boot.img`: stock base DTBs and an empty vendor ramdisk.

## Boot image checks

Run the separate boot image checks before device tests:

```sh
make check-boot
```

The checks verify the AVB hash, boot header, OS fields, `reboot=w`, `root=PARTLABEL=userdata`,
and legacy LZ4 data.
They do not prove that the phone can boot the image.
To compare the packed data with the build inputs, run
`bash boot/check.sh BOOT_IMAGE KERNEL_IMAGE INITRAMFS_IMAGE`.
Older images can contain a Zstd initramfs if the host had no `lz4` command.
The builder now requires `lz4` to prevent this compression change.

## Boot image build

To build only `boot.img`, run `make boot`. The boot builder downloads
signed kernel and boot support RPMs from COPR into a small Fedora root.
It builds a new initramfs with the files in `boot/`. It does not install
the desktop, extract userdata, or create an ext4 image.
Flash the resulting `boot.img` with matching userdata modules and a
compatible vendor boot image.

## Initramfs SSH and rescue

To enable SSH in the initramfs, put your public key in
`system-config/root/.ssh/authorized_keys` before the boot build.
An empty file disables initramfs SSH.
The builder creates an Ed25519 host key and adds `rd.debug` to the boot parameters.
It writes `known_hosts` beside the new boot image.
SSH accepts root public key authentication only. It stops before the root switch.
The RPM supplies the server, its helpers, and diagnostic commands.
The boot builder uses the current key file from this repository.
The private SSH host key stays under `build/boot/` and is reused on rebuild.

After the phone starts USB networking, connect with:

```sh
ssh -o UserKnownHostsFile=known_hosts \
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
    make -B boot
```

This image stays in the initramfs. Use `fastboot boot` for this diagnostic test.
Return to Fastboot mode to start another image.

## Vendor boot image

The `vendor_boot` partition contains device DTBs, vendor boot parameters,
and a vendor ramdisk. A stock device can need a matching `vendor_boot.img`
to start the Fedora kernel.
The separate [vendor boot builder](../vendor-boot/README.md) uses the included
stock GS101 base DTBs and an empty vendor ramdisk. It checks the completed
image before publication. The DTBs include their expanded DTS sources and
GPL-2.0-only license text. The builder needs no stock image input.

```sh
make vendor
```

The output is `vendor_boot.img` at the repository root. This build runs without root
access and does not build the kernel or userdata image.

## Automatic flashing

To flash all three images, use an unlocked Pixel 6a in bootloader Fastboot
mode. Power off the phone. Hold Volume Down and Power, then connect USB.

```sh
make flash
```

Make builds missing images and skips existing image files. The script checks
all three local images before writing. It requires one connected Bluejay
device, an unlocked bootloader, and bootloader Fastboot mode. To select a
device when more than one is connected:

```sh
make flash FASTBOOT_SERIAL=YOUR_DEVICE_SERIAL
```

The script writes `userdata`, `vendor_boot_a`, and `boot_a`. Userdata is
shared between slots. Flashing it replaces the existing userdata contents.
After all writes succeed, the script selects slot `a` and reboots the phone.
If a write fails, it stops before slot selection and reboot.

Userdata uses 128 MiB transfer chunks. This size passed the device flash test.
The bootloader rejected a 256 MiB chunk with `unsupported image size`.
The initial `Invalid sparse file format at header magic` message is expected
for the raw ext4 image. Fastboot then sends sparse chunks.
If a transfer fails, keep the phone in Fastboot mode and run `make flash` again.
Wait for SELinux relabeling and the automatic restart on first boot.

## Sleep test entry

Use `systemctl suspend` on the phone. This uses logind and sends the sleep
notice to ModemManager before kernel sleep. Starting `suspend.target`
directly bypasses this notice and does not test the normal desktop path.

`systemctl suspend` returns before the full sleep cycle ends. A measurement
helper must subscribe to logind's `PrepareForSleep` signal before it requests
sleep. Record the final readings only after the false resume notice.
Keep Wi-Fi SSH idle during a watched USB-free test. RTC release 4 passes
checked wake alarms. Use a tested alarm helper for unattended sleep. For
a manual wake test, the user must be available to press Power.

See [the USB-free test result](driver-support.md#unplugged-wi-fi-power-check)
for timing, the power estimate, and the remaining CPU idle and modem wake
checks. Keep the tested Wi-Fi D0 setting and automatic suspend disabled.

For a CPU idle trial, sample `cpu*/cpuidle/state*/s2idle/usage` and
`cpu*/cpuidle/state*/s2idle/time` before and after sleep. Ordinary `usage`
and `time` counters do not include these suspend entries. Read timer
interrupt changes as well. A visible desktop after wake does not qualify
sleep power. Do not use an automatic reboot timer during a watched test.

## Current power work

The builder requires runtime 55. Its power service includes the unused
TPU domain with GDC, MCSC, BO, G3AA, and TNR. The driver RPM owns the
public power sequence. Runtime owns startup and rollback. No private
firmware, test module, or local device record is an image build input.

The latest complete normal-boot USB-free test measures 144.00 mA /
583.31 mW with signed kernel 25, power 6, and runtime 55. RTC wake and
all six domain restoration checks pass. The target is 20 to 50 mA.
The earlier CPD RAM result is 119.99 mA / 488.28 mW. These samples are
not a controlled comparison. Functional tests with USB connected do not
measure battery power. See [the full result](idle-power-investigation.md#signed-kernel-25-thirty-minute-power-test).
A fresh ACPM query reports MIF at 421 MHz while the clock framework shows
a cached 2.028 GHz. No memory frequency policy is added. SICD, MIF sleep,
and the AoC memory-request path remain implementation work.
