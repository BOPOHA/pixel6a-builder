# Pixel 6a driver checks

The current package set uses stable names and versions. The kernel ABI
is `7.3.0-pixel6a.fc45.aarch64`. Kernel and driver RPMs use version `7.3.0`.
Runtime RPMs use `1.0-1.fc45`. The results below record earlier builds.
Repeat device tests after the new packages are installed.

These results record earlier Fedora 45 phone tests with the previous
Pixel 6a kernel builds. The builder contains the same startup
settings. On 25 December 2026, all three new images were flashed to slot
`a`. The new userdata image booted with signed runtime 1-9.
Extraction from retained super storage passed before static module loading
and udev coldplug. All checked runtime services passed after flashing
and a normal reboot. The earlier physical tests confirmed Phosh, battery
reporting, Settings, and Wi-Fi networks. The new visual check is pending.
The phone was then restored to stock Android. The user confirmed that
stock Android works. The new driver stages below have no device results.

| Function | Current result | Remaining test or limit |
| --- | --- | --- |
| Boot and storage | The new 3 GiB image mounts userdata and grows to 109 GiB. USB SSH works. | All three image writes passed. First-boot relabeling and a normal reboot passed. Slot `a` stays confirmed. |
| Display and touch | Native DSI and Phosh run. The user confirms screen output. | The user confirms screen-off wake during background video playback. Repeat cold boot tests. |
| Brightness | Logind changes 600 to 300 and restores 600. The user confirms the slider changes screen light. | Repeat after a clean install. |
| GPU | Mali-G78 Panfrost passes three shader and pixel checks. | Dynamic clocks and system suspend remain open. |
| Battery | Valid battery data and UPower reporting work. The user confirms the percentage. | Test unplugged use and cold boot without USB. |
| Charge control | The protected 80% policy runs. Charging stays inhibited above the limit. | Observe charging below 78% and stopping at 80%. |
| CPU | Three thermal zones, frequency limits, and the guard run. | Full stock limits and real hot-trip tests remain open. |
| Wi-Fi | The user confirms connection, routing, 440 Mbps download, and 230 Mbps upload. | Repeat reconnect and cold boot. |
| Bluetooth | Firmware startup and the 921600 baud setting pass. The controller is powered. | The user confirms Bluetooth mouse input. Headset sound and long Wi-Fi coexistence need physical tests. |
| Audio | All 69 AOC services and both factory calibration checks pass. Desktop audio starts muted. | The user confirms speaker playback and volume keys. The user confirms full volume with stock gain 17. Microphone and Bluetooth audio need physical tests. |
| Video | Signed MFC and GStreamer packages are installed. The H.264 decoder node starts and decodes a generated 1080p clip. | Hardware decoding continues after seeks to two seconds and zero. Test Video Player with a longer clip. |
| NFC | The controller registers. No card command was sent. | Test tag detection. |
| Camera GPIO | The GPIO driver registers with all outputs off. | The first camera package adds manual clock and PMIC tests. The modules compile for the previous kernel. Device tests and camera capture remain open. |
| Settings | The user confirms Settings works. | Test the remaining panels. |

Modem, GNSS, vibration, and hardware RTC are not qualified. The Pixel 6a
has no hardware support for USB-C display output. Do not add a driver
for this function. The Phosh power menu has a Suspend button for manual use.
Suspend and resume tests remain open. Keep automatic suspend disabled.
Enforcing SELinux remains open. The image uses permissive mode.

On 26 December 2026, five initial driver stages were checked without
device access. Each COPR package has an exact stable kernel ABI requirement.
None is included in userdata. None has a startup service. Build signed
test RPMs from COPR before device tests. Test one stage at a time.
Add startup settings only after the device tests pass.

| COPR package | Initial implementation | Remaining function |
| --- | --- | --- |
| `pixel6a-camera` | Camera clock reads and the stock PMIC power sequence. | Sensor clock, supply mapping, CSI, ISP, and capture. |
| `pixel6a-rtc` | Two RTC snapshots and a separate stock read latch test. | RTC class, hardware time setting, alarms, and backup power. |
| `pixel6a-vibration` | CS40L26A identification and a separate reset test. | Firmware, protected actuator output, and force feedback. |
| `pixel6a-gnss` | Dedicated SPI5 node, GPIO checks, a timed handshake, and one SSI frame. | GNSS class, firmware, userspace, and satellite fix. |
| `pixel6a-modem` | Existing PCIe state and a checked single-frame SIT codec. | Modem controller node, authenticated boot, mailbox, DMA, and WWAN. |

All seven test modules compile and link for aarch64 with the exact
the previous kernel development files. The GNSS overlay applies to the builder's
the previous kernel DTB. SIT codec tests pass with AddressSanitizer and
UndefinedBehaviorSanitizer. These are offline checks, not hardware passes.

Bluejay replaces the common CS40L25A node with CS40L26A. Use the Bluejay
audio Device Tree and its active-low reset and 6 ms control-port delay.
Do not use the common controller type or the CS40L50 driver.
The previous kernel has RTC, GNSS, WWAN, and memoryless force feedback support
disabled. It also has no modem PCIe controller node. The initial test
stages keep this kernel ABI. Native service integration needs a new
kernel build and separate qualification. A missing modem endpoint is a
dependency result. It does not prove modem operation.

The camera PMIC test switches power off before it returns. The vibration
test does not enable amplifier output. The RTC latch test writes only
the stock read-update sequence. No sensor register or calibration data
is written. Firmware and device keys stay out of these packages.

The new-image reboot test entered Fastboot. Slot `a` was not marked
successful and had one retry left. `fastboot set_active a` reset the retry
count. `fastboot reboot` then started Fedora and all runtime services passed.
The exact cause of that Fastboot entry is not confirmed. Runtime release
1-9 adds checked boot slot confirmation. The unit waits for battery setup
to finish. Requiring the charge timer canceled the first service job when
battery setup stopped that timer. The corrected service started after
reboot. Slot `a` stayed confirmed. No system or user units failed.
The new 3 GiB image contains signed runtime 1-9. All three flash writes
passed. First-boot relabeling finished. The service confirmed slot `a`
automatically. All checked runtime services passed. No system or user
units failed. A normal reboot after flashing passed. Slot `a` stayed confirmed.
Firmware extraction was skipped through the completion stamp. All checked
runtime services passed again. The devinfo partition stayed read-only.
`systemctl reboot --reboot-argument=bootloader` restarted Fedora during
the test. Use Power and Volume Down to enter bootloader Fastboot mode.

For physical tests, check what you see or hear on the phone. A compositor
capture does not prove panel output. A decoder node does not prove video
playback. Record failures and skipped tests.

The image contains no normal hardware test recovery timer. Each active
hardware probe uses a separate 180-second timer. Stop that timer only after
USB SSH, Phosh, and protection services pass. Keep the charge policy timer
active during normal use.
