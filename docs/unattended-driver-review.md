# Unattended driver review

Review date: 29 December 2026.

RTC time setting and boot time policy are now implemented. GNSS receive
validation is corrected. The device passed further NFC, video, and GPU
checks. Camera capture and satellite positioning remain incomplete.

## Work and remaining tests

Earlier user tests are identified below. An unattended test does not
replace a physical audio, display, tag, or vibration test.

| Driver or function | Work completed | Remaining work |
| --- | --- | --- |
| RTC | Added checked UTC time writes to the S2MPG10 RTC. Invalid dates and out-of-range years are rejected. Runtime reads RTC before system initialization and moves time forward only. A timer writes RTC after NTP synchronization. Signed RPM installation and normal reboot pass. | Add alarm IRQ support. Test wake alarms and backup retention after power removal. |
| GNSS | Fixed the missing length check in the second SSI header. Nine regression cases pass. Both modules compile for kernel 16. Device wake and the empty SSI transfer pass. GPIO and supply state are restored. | Implement the BCM47765 firmware startup protocol, receive useful payloads, add the Linux GNSS interface and gpsd support, and obtain a satellite fix. |
| NFC | Added `neard-tools` to userdata. Ten enable/poll/disable cycles and twenty polls with the controller kept powered pass. The tests read no tag data. Earlier user tests detected tags and read two ISO-DEP responses. | Repeat physical tag removal and data reading. The earlier timeout with neard active remains unexplained. Check controller ownership if it returns. NDEF and card emulation remain untested. |
| Video decoder | The native V4L2 decoder passed a ten-minute 1080p H.264 test. All 18000 frames were delivered with valid timestamps. The test used generated video and kept thermal and audio protection active. | Repeat long playback in the desktop app. Test other codecs and decoder state across suspend. |
| Camera | Added the manual camera test RPM to userdata. Repeated clock and PMIC tests on kernel 16. The PMIC test restored all output state. All four CIS clocks still report 24.576 MHz. No checked parent gives exact 24 or 26 MHz. | Correct clock control before sensor startup. Add supplies, sensor identification, CSI, ISP, and capture. |
| GPU | Repeated the signed Mesa shader check twenty times. The fixed 151 MHz operating point remains active. The desktop stays available. | Implement checked dynamic rates, voltage and thermal control, and GPU power transitions. |
| CPU and thermal control | The CPU guard remains active. The earlier packaged sleep fix passed three long cycles without a watchdog restart. | Qualify further operating points and thermal response. Keep the current limits until these tests pass. |
| Wi-Fi | Ten-minute Bluetooth discovery with ten Wi-Fi scans and thirty LAN echo replies passes at 5 GHz. Association and small LAN gateway checks pass. Earlier watched D0 sleep cycles lasted 85.5, 301.2, and 307.7 seconds without Wi-Fi, modem PCI, UFS, or kernel faults. | Reduce whole-device sleep power. Identify the later wake message. Test other Wi-Fi modes and headset traffic. |
| Bluetooth | Controller startup and ten-minute discovery with Wi-Fi scans and LAN echo replies pass. Wi-Fi stays connected. Earlier user tests passed mouse input and headset media audio. | Test headset microphone input, call routing, keyboard input, and long audio traffic with Wi-Fi. |
| Battery and charging | Gauge reporting and charge policy remain active. At 99 percent and about 30.6 C, charging is inhibited as expected. | Test USB removal, the 80 percent stop and 78 percent restart thresholds, temperature limits, and sleep power use. |
| Display and touch | Phosh and phoc remain active. The backlight interface is present. Earlier user tests passed touch, brightness, and screen wake. | Repeat physical display wake and input checks after the next image flash. |
| Audio and amplifiers | All 69 AOC services are present. Factory calibration and speaker protection remain verified. Earlier user tests passed speakers, browser microphone input, call speech, and call volume. | Test Bluetooth call routing and headset microphone input. No audio was recorded during this review. |
| Vibration | Existing firmware extraction, motor startup, and feedback settings remain installed. Earlier user tests passed the bounded pulse and incoming-call vibration. | Test full output gain and suspend. The current tested gain limit remains ten percent. |
| Modem, calls, and SMS | Modem startup and registration pass. Earlier user tests passed LTE data, SMS in both directions, call speech, ringtone, and volume control. | Qualify IMS/VoLTE, other carrier modes, and long-term operation. No cellular traffic, SMS, or call test was run during this review. |
| Boot, storage, and USB | The installed kernel 16 boot image remains in use. Root storage and both SSH paths pass. Startup services report no failures. Earlier long sleep tests had no UFS or PHY faults. | Rebuild all images and repeat flash validation after the new RPMs are available. |
| Trusty, GSA, and hardware helpers | Existing signed packages remain in use. AOC authentication, hardware nodes, firmware extraction, and protected startup pass. | Continue regression checks when the kernel or hardware node sources change. |

## RTC change

RTC release 3 keeps writes disabled by default. Runtime enables the checked
write path. The driver serializes reads and writes. It accepts years from
2000 through 2127. It uses the stock calendar registers and update latch
sequence. It does not change alarm, reset, oscillator, or watchdog settings.

Runtime release 31 starts RTC before `time-set.target` and `sysinit.target`.
The startup helper validates advancing RTC samples. It advances system time
only when RTC is more than two seconds ahead. It never moves time backward.
The normal reboot log shows RTC startup completing before Wi-Fi startup.

The UTC synchronization timer runs one minute after boot and then every
30 minutes. It writes only when NTP reports synchronization. It checks
hardware readback. The runtime RPM owns the service links, so upgrades and
fresh images use the same policy. RTC alarms remain unsupported.

## GNSS change

The SSI receive path has two headers. Both must reject a length above
8189 bytes. The first header already did this. The second header previously
accepted an invalid length and could report only the first 32 bytes.
Release 6 adds the missing check.

The regression test executes the receive function from the driver source.
It tests header limits, protocol error bits, transfer failures, empty data,
and valid data. The oversized second-header case fails with release 5 and
passes with release 6. The phone test confirms wake, transport, and state
restoration. The signed release 6 RPM also passed its runtime startup check. A zero-length header does not prove satellite reception.

The Broadcom BCM47765 receiver uses SPI5. The modem's separate GNSS firmware
path is not a substitute for its startup protocol. Firmware and location
data remain outside Git and COPR.

## Camera result

The PMIC sequence restores GPIO directions and output values. Clock checks
still block sensor startup. Stock and Fedora Device Tree metadata both give
24.576 MHz for the external oscillator. Changing that shared oscillator
to 24 or 26 MHz is not a justified fix. Camera clock control needs a checked
source and a separate bounded test before sensor power and identification.

## Packages and reproduction

The kernel ABI remains `7.3.0-pixel6a.fc45.aarch64`. No kernel or Device Tree
change was required for the RTC or GNSS fixes.

| Package | Version | COPR build |
| --- | --- | --- |
| `pixel6a-rtc` | `7.3.0-3` | [11607044](https://copr.fedorainfracloud.org/coprs/build/11607044) |
| `pixel6a-runtime` with RTC policy | `1.0-31` | [11607110](https://copr.fedorainfracloud.org/coprs/build/11607110) |
| `pixel6a-gnss` | `7.3.0-6` | [11607126](https://copr.fedorainfracloud.org/coprs/build/11607126) |
| `pixel6a-runtime` with GNSS dependency | `1.0-32` | [11607128](https://copr.fedorainfracloud.org/coprs/build/11607128) |

All four COPR builds passed. Runtime release 32 passed 65 package tests.
GNSS release 6 passed nine C regression cases. Host and phone RPM signature
checks passed. The signed runtime 32 and GNSS 6 RPMs passed installation
and normal reboot. RTC startup advanced system time at 7.13 seconds. GNSS
startup finished at 9.29 seconds and removed its test modules. The NTP-gated
RTC write passed at 61.53 seconds. Both SSH paths, Phosh, Wi-Fi LAN traffic,
modem registration, and all checked hardware services passed. No system
service failed and no recovery timer remained active.

Userdata requires runtime release 32. It also includes camera release 3
and `neard-tools`. Hardware settings and startup remain in RPMs. The builder
still obtains proprietary firmware from retained stock storage at first boot.
It needs no local firmware directory.

The image files were not rebuilt or flashed during this review. Existing
local image files can contain older packages. Run the normal commands to create a fresh checkpoint:

```sh
make clean
make build
```

Use `make flash` only when the phone is in Fastboot mode and the new image
files have been checked. Repeat the physical tests after this flash.

Temporary test logs and generated video remain under `build/night/` on the
build host. They are ignored by Git. No SSH key, proprietary blob, phone
number, SIM record, card payload, or audio recording was committed.

## Charge policy polishing, 29 December 2026

Runtime release 33 corrects missing checks in the timer. It checks battery
presence, health, voltage, capacity, and temperature before it permits
charging. Read errors select charge inhibit. A control write or readback
failure requests inhibit and reports failure. Manual and timer controls
use one lock. Charging stops at 80 percent and restarts at 78 percent.

Fourteen policy tests and the candidate device test pass. Signed COPR build
[11609055](https://copr.fedorainfracloud.org/coprs/build/11609055) passes all
79 runtime tests. Host and phone signature checks pass. Physical charge
current, USB removal, and threshold tests remain open. The earlier runtime
32 results above keep their original checkpoint versions.

The installed signed runtime 33 RPM passed verification and normal reboot.
Four automatic timer runs checked all five readings and selected charge
inhibit at 98 percent. Both SSH paths, Phosh, modem registration, and
protection services passed. No system service failed. Physical charge
current and USB removal tests remain open.

## USB-free sleep measurement, 29 December 2026

Kernel 16, modem 17, Wi-Fi 9, and runtime 33 passed a 708.565-second
whole cycle through logind. Both sleep notices passed. Wi-Fi resumed D0
without a timeout. The CPU guard had no restart. The boot ID stayed
unchanged, and no system service failed. The user confirmed an early
screen wake. A modem wake GPIO request was recorded around resume.
Its message needs identification before notification policy changes.

The gauge used 48000 microampere-hours. This gives a coarse whole-device
estimate of 244 mA and 1.02 W. USB stayed disconnected. CPU idle and idle
tick suppression are disabled in the kernel. The phone has no CPU idle
driver. These functions need a separate kernel test. Automatic suspend
remains disabled.

The first two measurement helpers started `suspend.target` directly and
bypassed logind. They did not send ModemManager its sleep notice. Their
short cycles are invalid for normal-suspend qualification. The corrected
helper uses logind and waits for its resume notice. This helper correction
did not change the installed driver RPMs.

A second USB-free cycle lasted 1401.790 seconds. The user confirmed that
the screen stayed off until Power. Both logind notices passed. Wi-Fi
restored D0 without a timeout. The CPU guard had no restart. The boot ID
stayed unchanged, and no system service failed. Charge use was 100000
microampere-hours. The coarse whole-cycle estimate was 257 mA and 1.06 W.
Temporary tracing recorded SIT responses after resume. It recorded no
SIT receive header during the sleep interval. This does not explain the
earlier unrequested wake. Temporary modem tracing and recovery were removed.

The ten-minute Wi-Fi and Bluetooth check lasted 605.212 seconds. All ten
Wi-Fi scans, thirty LAN echo replies, and sixty Bluetooth checks passed.
Wi-Fi stayed connected at 5200 MHz. Discovery stopped correctly. The CPU
guard had no restart, and no system service failed. Headset traffic,
2.4 GHz Wi-Fi, and access point mode remain open.

## Idle tick trial, 29 December 2026

The local RAM kernel selects idle tick suppression and keeps CPU idle
disabled. Driver startup and a 2667.245-second USB-free cycle pass. Modem
IRQ 190 caused wake before the user's later Power press. The whole-cycle
gauge estimate is 216 mA and 0.88 W. This is one coarse sample. Power use
and the modem wake message remain open. Wi-Fi D0 resume passes.

Both sleep notices and the measurements were saved. An expired automatic
reboot timer caused two test-only failures at resume. They were cleared,
and temporary wake diagnostics were removed. No system service then failed.
Future watched tests must not use this automatic reboot timer.

COPR source eae18b1 adds the tested setting to kernel release 17. Build
[11609814](https://copr.fedorainfracloud.org/coprs/build/11609814) is pending.
Signed installation and normal boot remain required for persistence.
A separate native PSCI CPU idle kernel and modules compile. Its RAM image
passes boot checks. The checked public layouts and existing exports match
kernel 16. RAM startup passes, including both SSH paths and all eight idle
states. The USB-free cycle lasted 1631.575 seconds. Power button IRQ 133
caused the recorded wake. Wi-Fi D0 and protection services recovered.
No system service failed, and the CPU guard had no restart.

The PSCI trial does not pass the power check. Its coarse estimate was
349 mA and 1.39 W. Each CPU recorded about 35 to 41 million suspend idle
entries. Timer interrupts increased by millions. These results require a
separate check of PSCI return values and timer state. Keep this trial out
of the RPM. The tested tick-only package remains separate. Temporary modem
and wake tracing were removed without restarting the modem file service.
No partition was flashed. See [the detailed result](driver-support.md#psci-cpu-idle-trial).
