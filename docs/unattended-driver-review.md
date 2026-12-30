# Unattended driver review

Review date: 30 December 2026.

RTC time and alarm writes, four native video codecs, and ten-bit capture
pass. All three camera sensors now pass continuous RAW capture and
software preview tests. The normal user receives preview frames, and
the camera portal detects the temporary capture device. GPS returns
CRC-valid synchronization and chip-version replies. Controlled Camera app capture also passes on all three sensors. Automatic
camera power and discovery, image quality, and satellite positioning
remain open.

## Work and remaining tests

Earlier user tests are identified below. An unattended test does not
replace a physical audio, display, tag, or vibration test.

| Driver or function | Work completed | Remaining work |
| --- | --- | --- |
| RTC | Checked time and alarm writes pass. Signed RTC 4 and runtime 36 pass normal reboot. Nine awake alarms produce IRQ 128 and RTC events. USB-free cycles of 60.3 and 299.9 seconds and four decoder sleep cycles wake from RTC. | Test longer wake cycles and backup retention. Startup does not set an alarm time. |
| GNSS | Signed GNSS 8 and runtime 37 pass the bounded startup test. The stream parser handles split frames and ACKs. CRC-valid replies identify the ASIC and ROM. All hardware state is restored. | Firmware loading, Linux GNSS, GPS service integration, and a satellite fix. |
| NFC | Added `neard-tools` to userdata. Ten enable/poll/disable cycles and twenty polls with the controller kept powered pass. The tests read no tag data. Earlier user tests detected tags and read two ISO-DEP responses. | Repeat physical tag removal and data reading. The earlier timeout with neard active remains unexplained. Check controller ownership if it returns. NDEF and card emulation remain untested. |
| Video decoder | Signed MFC 3 and GStreamer 4 pass normal reboot. All four codecs pass 900 Full HD frames each, stopped and truncated streams, and full-stream recovery. Each retains decoder state across RTC-woken sleep and then delivers 300 frames. H.264 High, HEVC Main, and HEVC Main 10 pass 4K checks. Video Player starts in Wayland and uses the native decoder. | Confirm physical playback quality. Test further profiles and damaged streams. |
| Camera | All three sensors pass 20 full-size RAW buffers, three RGB frames, and three GStreamer previews per test. The normal user receives frames, and the desktop portal detects the device. Memory and hardware restoration checks pass. | Main pattern output, automatic power control, automatic Camera app power and discovery, autofocus, image quality, and sleep power. |
| GPU | Fifty further signed Mesa runs pass all 150 shader and pixel checks. The fixed 151 MHz operating point remains active. The desktop stays available. | Implement checked dynamic rates, voltage and thermal control, and GPU power transitions. |
| CPU and thermal control | The CPU guard remains active. The earlier packaged sleep fix passed three long cycles without a watchdog restart. | Qualify further operating points and thermal response. Keep the current limits until these tests pass. |
| Wi-Fi | Ten-minute Bluetooth discovery with ten Wi-Fi scans and thirty LAN echo replies passes at 5 GHz. Association and small LAN gateway checks pass. Short signed-kernel RTC sleep cycles pass with D0 retention. An immediate repeat fails because the scan wake lock remains active. | Correct the scan and suspend race. Reduce whole-device sleep power. Identify the later modem wake message. Test other Wi-Fi modes and headset traffic. |
| Bluetooth | Controller startup and ten-minute discovery with Wi-Fi scans and LAN echo replies pass. Wi-Fi stays connected. Earlier user tests passed mouse input and headset media audio. | Test headset microphone input, call routing, keyboard input, and long audio traffic with Wi-Fi. |
| Battery and charging | Gauge reporting and charge policy remain active. At 80 percent and 30.2 C, the policy selects charge inhibit. Health is Good. | Repeat the physical 80 percent stop test. Test the 78 percent restart threshold, USB removal, temperature limits, and sleep power use. |
| Display and touch | Phosh and phoc remain active. The backlight interface is present. Earlier user tests passed touch, brightness, and screen wake. | Repeat physical display wake and input checks after the next image flash. |
| Audio and amplifiers | All 69 AOC services are present. Factory calibration and speaker protection remain verified. Earlier user tests passed speakers, browser microphone input, call speech, and call volume. | Test Bluetooth call routing and headset microphone input. No audio was recorded during this review. |
| Vibration | Existing firmware extraction, motor startup, and feedback settings remain installed. Earlier user tests passed the bounded pulse and incoming-call vibration. | Test full output gain and suspend. The current tested gain limit remains ten percent. |
| Modem, calls, and SMS | Modem startup and registration pass. Earlier user tests passed LTE data, SMS in both directions, call speech, ringtone, and volume control. | Qualify IMS/VoLTE, other carrier modes, and long-term operation. No cellular traffic, SMS, or call test was run during this review. |
| Boot, storage, and USB | Signed kernel 19 is installed in boot_a and the root filesystem. Its full partition readback matches. Normal boots pass. The temporary recovery guard is removed. Root storage, startup services, Wi-Fi, and modem registration pass. Earlier clean RAM sleep tests had no UFS or PHY faults. | Rebuild all images and repeat flash validation after the new RPMs are available. |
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
fresh images use the same policy. Release 3 did not support RTC alarms.
Release 4 adds the checked alarm path described below.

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
[11609814](https://copr.fedorainfracloud.org/coprs/build/11609814) passed on
29 December 2026.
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

The diagnostic v2 RAM test lasted 1269.867 seconds with USB disconnected.
Power button IRQ 133 caused the first recorded wake. The desktop returned
in one second. The checked services, modem registration, and Wi-Fi D0
resume passed. No checked hardware or kernel error occurred.

The counters recorded 200101794 failed PSCI sleep attempts. CPU PM passed.
Firmware returned `0` locally without CPU context loss. Linux mapped this
path to `-95`. The idle core then repeated the failed entry. The timer
handler recorded real expirations and no `IRQ_NONE` result. The first failed
sleep sample had its physical timer disabled. The firmware cause remains
open. The coarse whole-cycle power estimate was 312 mA and 1.19 W.

A GS101 WFI fallback RAM candidate compiles and passes boot image checks.
The checked public layouts and existing exports match kernel 16. It waits
for an interrupt after a failed sleep entry. It records the sleep state as
rejected. RAM boot and watched validation remain required. The candidate
is not persistent. Kernel 17 keeps CPU idle disabled. COPR build 11609814
passed on 29 December 2026.

The WFI RAM candidate then passed a 516.790-second USB-free cycle. The
screen stayed off until Power. The desktop returned in 1–2 seconds.
There were 17 failed sleep attempts and 17 WFI waits across all eight CPUs.
Timer IRQs increased by 1574, or about 3.05 per second over the full cycle.
The retry loop stopped. The coarse whole-cycle estimate was 223 mA and
0.86 W. This is not a controlled power comparison.

The checked driver errors were zero. Services, modem registration, Wi-Fi
scanning, small LAN transfers, and Bluetooth discovery passed after resume.
The CPU guard had no restart. Wake logging was disabled after collection.
Deep PSCI sleep remains open. A clean source patch is prepared without
diagnostic counters. Signed kernel boot and modem wake review remain
required before persistence. No partition was flashed.

The second WFI cycle lasted 1959.717 seconds. It exceeded the planned
five-minute interval. Modem IRQ 190 caused wake, and its GPIO read `1`.
The user reported wake before Power. The retry loop stayed stopped:
16 failed sleep attempts and 16 WFI waits across all eight CPUs. Timer IRQs
increased by 747, or about 0.38 per second over the full cycle. No timer
handler call occurred in the sleep phase. The coarse whole-cycle estimate
was 231 mA and 0.88 W. Driver errors were zero. Services, modem registration,
Wi-Fi scans, LAN transfers, and Bluetooth discovery passed after resume.
The CPU guard had no restart.

The retained log does not identify the modem message. Header tracing was
disabled during this cycle. A new header-only test is prepared with the
existing SIT reader and kernel channel logging. Modem wake policy remains
unchanged. The clean kernel and modules compile. Image checks and the
35 checked public layouts pass. Existing export records match kernel 16.
The clean image passed RAM boot and startup checks on all eight CPUs.
The running image hash matches the prepared kernel. Diagnostic counters
are absent. No system service failed. Both SSH paths work. Wi-Fi scanning, small LAN transfers, Bluetooth discovery, and modem
registration pass. The clean-kernel sleep result is recorded below.
COPR source and boot partitions are unchanged.

## Clean WFI sleep result, 30 December 2026

The clean kernel passed a 2732.097-second USB-free cycle, or 45 minutes
32 seconds. Power button IRQ 133 caused wake. The user reported desktop
return in 1–2 seconds. Both logind notices passed. The boot ID stayed
unchanged. Wi-Fi resumed its retained D0 endpoint.

The timer IRQ count increased by 1515, or about 0.55 per second over the
full cycle. The failed-entry retry loop did not return. The accepted
suspend idle counters stayed at zero. Rejected counters include normal
idle calls before and after sleep, so they do not give a separate WFI
sleep count. The clean kernel has no diagnostic counters.

Header tracing recorded modem responses before the sleep handshake and
after resume. It recorded no receive header between the completed
handshake and wake. No unrequested modem wake occurred in this cycle.
The message from the earlier modem wake remains unidentified.

Kernel, Wi-Fi, modem PCIe, UFS, and PHY error checks were zero. Services,
modem registration, Wi-Fi scans, small LAN transfers, and Bluetooth
discovery passed after resume. The CPU guard had no restart.

Battery level changed from 73% to 69%. The gauge recorded 170000
microampere-hours. The coarse whole-cycle estimate was 224 mA and
0.89 W. Temperature changed from 33.3 to 26.5 degrees Celsius. This is
not a controlled power comparison. Lower sleep power remains open.

The clean fix is ready for RPM packaging. Deep PSCI sleep remains
unresolved. COPR build 11609814 for the separate tick-only kernel 17
passed. The WFI fix still requires a signed RPM and normal boot test.
No partition was flashed.
Temporary SIT and wake tracing were removed after collection. The modem
file service PID stayed unchanged. Service checks passed after cleanup.

## Kernel release 18 RPM build, 30 December 2026

COPR source commit `436ef93` adds the clean GS101 sleep fallback to kernel
release 18. The RPM checks successful and failed callback returns, WFI
waits, rejected counters, balanced CPU context calls, and GS101 selection.
All four UFS check groups pass locally. The patch style check has zero
errors and warnings. The kernel ABI stays `7.3.0-pixel6a.fc45.aarch64`.

COPR build [11611162](https://copr.fedorainfracloud.org/coprs/build/11611162)
passed. The host and phone checked the RPM signature. The normal
`make -B boot KERNEL_PACKAGE=kernel-pixel6a-7.3.0-18.fc45.aarch64` command
built `boot.img`. Header v4, OS version 17.0.0, patch level 2026-12,
legacy LZ4, AVB, and kernel content checks passed. The image SHA-256 is
`2ba2e7e370bb8e3f61e66b891d55781538510e86cd1a256e251596918e674db1`.

The installed RPM and `boot_a` now contain kernel release 18. The old
partition image was saved. Full partition readback matched the new image.
Two normal boots passed with different boot IDs. The second boot used no
temporary RAM recovery guard. Slot confirmation, Phosh, protection services,
modem registration, Wi-Fi scans, small LAN transfers, and Bluetooth
discovery passed. No system service failed. No new checked kernel, UFS,
PHY, modem PCIe, or Wi-Fi fault occurred. Known startup notices matched
the prior RAM boot and were counted separately.

The sleep fallback is persistent. The builder requires kernel release 18
or later for both boot and userdata. Userdata and vendor boot were kept.
The signed image still needs a watched sleep test. The earlier 45.5-minute
sleep result used the clean RAM build of the same source fix. Deep PSCI
sleep and lower sleep power remain open.

## RTC alarm source review, 30 December 2026

The phone has the native `s2mpg10-rtc` MFD child and alarm IRQ resource 128.
The native Linux 7.3 `rtc-s5m.c` driver supports this child. The current
kernel does not enable that driver. The tested RTC release 3 remains
persistent and supplies the clock policy.

The local review found four gaps in the native RTC source. Its S2MPG10
alarm pending check uses S2MPS14 register 8 instead of S2MPG10 STATUS2
register 13. Its update wait returns zero after exhausted retries. Its
weekday conversion returns 1 through 7 instead of 0 through 6. Its time
read does not use the stock low-to-high latch sequence and delay.
The pinned Google source confirms the status register, alarm bit 2,
weekday format, and latch sequence.

Local corrections compile for ARM64 with `W=1`. The actual update function
passes eleven completion, timeout, and read-error cases. Calendar conversion
passes all seven weekdays and alarm compare bits. The source patch has no
style errors or warnings.

A separate read-only device test uses the native child. It keeps RTC control,
reset settings, alarm settings, and IRQ handling unchanged. Advancing time
reads and the saved hardware alarm state pass after the latch correction.
The saved alarm is enabled and not pending. No new alarm was set. The test
removes its module and restores RTC release 3 and both clock services.
Readback passes after restoration. The test code stays in `/tmp`.

Alarm IRQ handling, checked alarm writes, runtime class compatibility, and
wake tests remain open. Keep automatic wake alarms disabled. Do not load
the unmodified native driver. Its probe writes RTC control, commits alarm
state, and registers a cold-reset watchdog handler.

## Kernel 18 unattended driver checks

Ten NFC enable, poll, and disable cycles pass. The original controller power
state is restored. No tag data is read. The hardware H.264 decoder delivers
all 300 generated 1920 by 1080 frames in ten seconds with valid timestamps.
These tests use the persistent signed kernel 18. Earlier physical audio,
display, vibration, headset, and tag tests still need later regression checks.

## Charge-inhibit observation, 30 December 2026

At 87 percent, the automatic policy selects `inhibit-charge`. Ten gauge
samples with USB connected read about -14.4 to +11.3 mA. The charger reports
`Not charging` in all ten samples. Battery health is Good and temperature
is 30.4–30.5 degrees Celsius. The battery status changes with the small
current sign. This does not show significant charging. The observation is
not an external current measurement. The exact 80 percent stop and
78 percent restart transitions remain untested.

## Kernel 18 Wi-Fi and Bluetooth test, 30 December 2026

A 605.443-second test passes on the persistent signed kernel. Ten Wi-Fi
scans, thirty LAN echo replies, and sixty Bluetooth state checks pass.
Wi-Fi stays connected. Bluetooth discovery stops correctly. The test
uses only the local network. No cellular data, SMS, or call test is run.
Headset traffic, other Wi-Fi modes, and signed-image sleep tests remain open.

## Native RTC alarms and video codecs, 30 December 2026

RTC release 4 binds the existing S2MPG10 MFD child. It uses the named
alarm IRQ and native register maps. Alarm writes check dates, update
completion, and hardware readback. The C tests cover busy updates, timeout
limits, and all alarm I/O failure points. Six awake alarms pass during
module tests. The final three also pass module removal and clock service
restoration. Three further alarms pass after signed installation and
normal reboot. Each produces IRQ 128 and RTC alarm flags. All test alarms
are cancelled. No sleep or cellular test is used.

The imported MFC driver already has native HEVC, VP8, and VP9 paths. The
earlier qualification patch exposed H.264 only. Release 3 uses one codec
check for format lookup and enumeration. All four codecs pass three
Full HD, eight-bit stream starts, with 900 frames per codec. H.264 and HEVC
pass changes from 720p to 1080p and then 360p, with 30 frames at each size.

GStreamer release 4 maps Samsung fourcc `PM12` to two-plane `P010_10LE`.
The missing mapping stopped ten-bit capture. Signed HEVC and VP9 now each
deliver all 300 ten-bit frames. The first three native P010 frames match
software decode. Eight-bit pixel checks pass for all four codecs. Native
P010 is compared directly. Conversion to another ten-bit format introduced
one-value rounding differences in the earlier test.

After normal reboot, each signed codec passes a stopped stream, a truncated
stream, and a further complete 300-frame stream. Cleanup finishes within
the test limit. The reusable check is in the COPR driver source. These
checks use synthetic local files. Desktop playback, more profiles and
damaged streams, and decoder state across sleep remain open.

| Package | Release | Signed COPR build |
| --- | --- | --- |
| `pixel6a-rtc` | `7.3.0-4` | [11611487](https://copr.fedorainfracloud.org/coprs/build/11611487) |
| `pixel6a-mfc` | `7.3.0-3` | [11611543](https://copr.fedorainfracloud.org/coprs/build/11611543) |
| `pixel6a-gstreamer-v4l2` | `1.28.10-4` | [11611544](https://copr.fedorainfracloud.org/coprs/build/11611544) |
| `pixel6a-runtime` | `1.0-36` | [11611577](https://copr.fedorainfracloud.org/coprs/build/11611577) |

Host and device signatures pass. All four RPMs are installed. Normal boot
passes on signed kernel 18. Phosh, boot slot confirmation, RTC, modem
registration, Wi-Fi scans, LAN echoes, Bluetooth discovery, and protection
services pass. No system service fails. New checked kernel, UFS, PHY,
modem PCIe, and Wi-Fi fault counts are zero. Known startup notices are
counted separately. The battery reports 88 percent and Good health.

Runtime 36 owns the MFC 3 and GStreamer 4 dependencies. The builder
requires runtime 36 for future userdata images. RTC startup checks wake
capability and does not set an alarm time. Linux holds a wake-capable RTC
module. Use a normal reboot for module replacement. Wake from sleep and
backup retention remain open.

Eight further CPU guard tests pass locally. They check sensor failures,
invalid values, each hot CPU sensor, battery limits, and recovery
hysteresis. The existing RPM build passes 79 runtime tests. No real heat
test or CPU limit change is used.

GNSS firmware startup, camera clock control, and dynamic GPU rates remain
implementation work. The camera clock audit finds no exact 24 or 26 MHz
parent. A shared PLL also supplies memory and core paths. Keep that rate
until its dependencies are understood. GNSS transport tests do not prove
firmware startup or satellite reception.

The final signed update also passes a 302.7-second Wi-Fi and Bluetooth
check. Five Wi-Fi scans, fifteen LAN echo replies, and thirty Bluetooth
state checks pass. Discovery stops correctly. The CPU guard has no restart.
The desktop user has no failed services. Settings, Calls, Chatty, Video
Player, and Terminal are installed. No cellular traffic is used.

## Further signed-package tests, 30 December 2026

These tests use the same installed signed packages and normal boot ID.
USB is disconnected. The sleep helper uses logind and checks both
`PrepareForSleep` notices. It sets a temporary RTC alarm and cancels it
after each test. It does not use a reboot timer. SSH stays quiet during
sleep. Protection services and the tested Wi-Fi D0 setting stay active.

The first RTC cycle lasts 60.329 seconds. `CLOCK_MONOTONIC` advances
1.658 seconds. Native IRQ 128 and the RTC event counter each increase by
one. Both notices pass. The alarm is cancelled, and no service fails.
This confirms short RTC wake on signed kernel 18. It does not test backup
retention. The short gauge difference does not give a controlled power
measurement.

Each native decoder stays prepared across an RTC-woken sleep cycle.
After wake, it delivers all 300 frames with valid timestamps and stops
within the cleanup limit.

| Codec | Whole cycle, seconds | Monotonic advance, seconds | Result |
| --- | ---: | ---: | --- |
| H.264 | 45.445 | 1.367 | Pass |
| HEVC | 45.314 | 1.342 | Pass after a quiet interval |
| VP8 | 44.473 | 1.404 | Pass after a quiet interval |
| VP9 | 45.033 | 1.381 | Pass after a quiet interval |

The first HEVC attempt starts a few seconds after H.264 resume. It does
not enter sleep. The Wi-Fi log reports only the scan wake lock as active.
The driver receives firmware D3 ACK, restores D0, and returns `-1` from
the suspend callback. Systemd reports `Operation not permitted`.
MFC sleep and wake commands complete. The RTC alarm is cancelled.
The recorded test failure is cleared before further tests.

HEVC, VP8, and VP9 then pass with a twenty-second quiet interval before
each sleep request. This isolates the codec state test. It does not fix
the Wi-Fi scan and suspend race. No wake lock, IRQ, or modem reset is
used to bypass the failure. Keep this case in the Wi-Fi work list.

H.264 High profile passes 120 Full HD frames and 60 4K frames. HEVC Main
and Main 10 each pass 60 4K frames. The first three frames of each stream
match software decode. The ten-bit check compares native P010 directly.
Video Player starts in the existing Wayland session, uses the native
H.264 decoder, and stays available for 22.4 seconds. The test application
is closed afterward. Physical image and sound quality remain open.

Fifty further signed GPU runs pass all 150 shader and pixel checks at
151 MHz. The camera clock audit still reports 24.576 MHz on all four
outputs. No current parent gives exact 24 or 26 MHz. No clock, voltage,
PLL, or sensor state is changed. The 79 existing runtime tests, eight
further CPU guard tests, and nine GNSS receive cases pass locally.

Generated streams and exact test logs remain in `build/night/`. No
cellular traffic, call, SMS, audio recording, or physical thermal test is
used. GNSS firmware startup, camera capture, and dynamic GPU rates remain
implementation work.

The further RTC cycle lasts 299.871 seconds. `CLOCK_MONOTONIC` advances
1.311 seconds. Native IRQ 128 and the RTC event counter each increase
once. Both logind notices pass. The alarm is cancelled, and no system
service fails. Battery health stays Good. Temperature changes from 30.1
to 29.6 degrees Celsius. Capacity changes from 84 to 83 percent.

The gauge difference is 22000 microampere-hours. This gives a coarse
whole-cycle estimate of 264 mA and 1.08 W. It includes cycle overhead.
It is one sample and does not give a controlled comparison. Sleep power
remains open. The calculation uses `CLOCK_BOOTTIME`. Instantaneous
current and CPU idle counters do not replace this cycle measurement.

After wake, the installed GNSS startup check passes. Its SSI status,
announced length, and received length are zero. The check restores GPIO
and supply state and removes both test modules. This confirms transport
startup after sleep. It does not confirm firmware startup or positioning.

The further wireless check passes one Wi-Fi scan, three LAN echo replies,
and three Bluetooth discovery checks. Discovery stops correctly. No
cellular traffic is used. The final system and user service checks have
zero failures. Phosh, all 69 AOC services, both amplifier protection
firmware paths, modem registration, and the CPU guard remain active.
The CPU guard has no restart. The battery reports 83 percent, Good health,
and 29.9 degrees Celsius.

The final RPM check finds differences only in eleven generated module
index files. Driver installation rebuilds these files. Driver files pass
verification, and module lookup passes without loading extra modules.
The quiet repeat and five-minute test have zero checked kernel, UFS,
PHY, modem PCI, or Wi-Fi faults. The earlier scan wake lock failure stays
recorded separately. No test alarm or running sleep test remains.


## Camera and GNSS implementation, 30 December 2026

Bluejay has front IMX355, rear IMX363, and rear wide-angle IMX386 sensors.
The camera release 4 source imports the public rear sensor and GS101 CSI
code as separate patches. Original licenses and copyright text stay in
the imports. A later patch adds explicit Bluejay probe guards and Linux
API changes. All five modules compile against the exact kernel 18 files
with Clang and W=1. Twelve tests execute the actual sensor clock checks.

Kernel 19 source adds the public IMX355 24.576 MHz clock entry. It does
not retune a shared PLL. Four lanes use a 368.64 MHz link. IMX386 has a
24.576 MHz table and a 774.144 MHz link. IMX363 still accepts only 24 MHz.
Its table does not match the current output or the stock 26 MHz setting.

The front ID trial stops at S2MPG11 LDO15S enable with EPERM. The common
Device Tree omits this regulator's constraints. Kernel 19 source adds
its stock 1.8 V definition. It stays off at boot. The fragment passes
checks against the signed kernel 18 Device Tree. The complete patched
Device Tree compiles. A new kernel boot must test the change. Do not
rebind the shared PMIC regulator driver on the running phone.

The PMIC read extension passes on the phone. It reads all seven factory
voltage settings, limits, range bits, and bypass bits. The LDO matrix
stays zero. GPIO output returns to zero and direction returns to 63.
No voltage or OTP register is written. This tested read extension is
in COPR source. The front ID trial stays separate until supply control,
clock pins, and cleanup pass. No sensor ID or camera frame has passed.

GNSS release 7 source adds an explicit bounded BBD synchronization test.
Nine SSI receive tests and fourteen synchronization and write tests pass.
A 35-byte device SPI transfer times out. Two shorter SSI stream writes
and one synchronization request send 45 payload bytes. One hundred
receive polls return no valid reply. The three supplies, GPIO values,
controller state, and protection services are restored after each test.

Read-only stock inspection finds LHD, stock gpsd, and SensorHub.patch.
Both programs require the Android linker and libraries. Stock gpsd also
needs sensor-service and RIL integration. Firmware extraction alone does
not provide GPS. No proprietary file or location record enters Git or
COPR. No second SIT reader is started.

These new source changes have not been published or installed as signed
RPMs. Kernel 18 and the earlier signed checkpoint remain installed.
No image or partition was flashed during this work.

## Driver coverage and sleep power

Incomplete drivers can affect sleep, wake, and power use. This is a
possible cause for each driver, not a confirmed cause. Keep the manual
camera and GNSS modules removed for the normal baseline. Record loaded
modules, active services, regulator state, and wake sources before and
after each cycle. Then test one newly active driver at a time.

The camera PMIC output state and all three GNSS supply states are restored
after the manual tests. This rules out those test references remaining
active. It does not prove that all device power domains reach deep idle.
GPU power transitions, camera domain control, GNSS firmware sleep, the
Wi-Fi scan race, and modem wake messages remain separate work items.
Automatic suspend stays disabled until these checks pass.


## SPI correction and interface inventory

The GNSS-only diagnostic controller reproduces the 35-byte fault. Its
transmit FIFO level is 34, receive level is zero, and no interrupt arrives.
The existing polling path completes the same transfer. The native driver
selects polling when DMA channels are absent, but ignored this setting
for PIO transfers above 32 bytes. Kernel 19 source corrects the selection.
Normal interrupt mode, DMA, and error IRQ handling stay available.

Sixty-four cases execute the actual transfer selection code. They cover
polling, interrupt, DMA, and FIFO boundaries. The old source fails and
the new source passes. The exact correction passes a device repeat. Its
35-byte receive FIFO fills and transmit FIFO drains. The GNSS test sends
all 45 startup payload bytes. It still gets no valid reply after one
hundred polls. All temporary modules are removed. GPIO, supply, and USI
state is restored. No system service fails.

The phone exposes no Linux IIO device. iio-sensor-proxy is installed but
inactive. Motion, compass, automatic brightness, and proximity support
need a stock transport audit and a Linux interface. Their physical power
state is not established by the missing IIO interface.

fprintd and libfprint are absent. Fingerprint hardware and secure service
integration have no test evidence. Installing these packages alone would
not qualify the hardware. These functions must be in the coverage list.


The final standard power-interface read reports the GPU runtime state as
suspended and the MFC domain as off. Camera I/O and the three GNSS supplies
are disabled. These are one-time interface readings. They do not prove
whole-device deep idle or exclude an incomplete driver as a power cause.
The final health check reports 70 percent battery, Good health, and
30.4 degrees Celsius. System and user units report no failures. CPU
protection, charge policy, protected audio, and SSH remain active.


A read-only stock inventory identifies the USF sensor libraries, sensor
multihal service, generic context-hub service, and Goodix fingerprint
service. Static inspection finds display_info, hall_effect_service,
magcc, and uinput device paths in USF. The Goodix startup file names
/dev/goodix_fp and /dev/fth_fd. These path names are integration leads.
They do not prove a working driver. No Android service was started.
Private stock inputs stay on the phone and outside Git and COPR.

## Earlier local kernel 19 test image

The diagnostic image is `build/night/kernel19-test/boot.img`. It contains
the new kernel and our kernel 18 initramfs. All 55 COPR source patches
apply without fuzz. The kernel, modules, and Bluejay Device Tree compile.
Header v4, OS 17.0.0, patch level 2026-12, LZ4, PARTLABEL root,
64 MiB size, AVB, and image hash checks pass. The manifest records source
hashes and two generated host capability differences.

This local diagnostic image was not booted or flashed. The later signed
COPR kernel 19 replaced the installed kernel 18 checkpoint. The following
RAM test plan records the earlier preparation stage.

Before a RAM boot, save and verify the installed kernel 18 `vmlinuz`.
Stage the matching new uncompressed `Image` for the runtime build-note
checks. Keep the installed `Image.lz4` and boot partition unchanged.
After the test, restore the saved `vmlinuz` before a normal kernel 18
reboot. The image directory contains the manifest and test instructions.

Test front camera supply, reset, clock pins, and sensor ID first. Then
test the rear sensors and raw capture. GNSS needs a valid startup reply
before satellite tests. Check supply and clock restoration after each
manual test. Repeat the sleep power baseline after each driver becomes
active. A successful transfer or frame does not prove correct sleep power.

## Signed package publication and Camera app

COPR source commit `414927a` contains the camera and SPI changes.
Commit `bb7f693` adds the driver patch whitespace rules. The first three COPR
package builds use this source commit. Camera 6 later uses `158ce36`. Earlier queued builds pointed
to an old commit. They were canceled before device installation.

| Package | Release | COPR build |
| --- | --- | --- |
| kernel-pixel6a | 7.3.0-19 | [11620829](https://copr.fedorainfracloud.org/coprs/build/11620829) |
| pixel6a-camera | 7.3.0-4 | [11620834](https://copr.fedorainfracloud.org/coprs/build/11620834) |
| pixel6a-gnss | 7.3.0-7 | [11620835](https://copr.fedorainfracloud.org/coprs/build/11620835) |

All three COPR builds pass. Host and phone RPM signature checks pass.
The normal `make boot` build passes with the signed kernel 19 RPM. Its
header, AVB footer, kernel, initramfs, and hash checks pass. The full boot_a
readback matches. Signed installation and two normal boots pass. Userdata
and vendor boot are kept. Camera and GNSS package requirements
select kernel 19. The builder selects kernel 19. Its later update requires camera release 6.

GNOME Camera `snapshot-51.0-2.fc45.aarch64` is installed on the phone.
Its Fedora package signature and desktop file checks pass. Userdata now
installs this package. Camera capture remains incomplete. The app needs
working sensor and capture interfaces before it can take a picture.

## Pin control debug read fault

A broad read of pin control debug files on kernel 18 causes a synchronous
external abort in `samsung_pinconf_rw`. A later reader blocks in
`pinmux_pins_show`. The required front clock pin read succeeds before this
fault. Its off-state is function 0, value 0, pull-down 1, drive 0,
power-down function 2, and power-down pull 1. The pin is unclaimed.

Do not repeat a broad pin control scan. Read only the required controller
after checking its power state. The kernel fault needs a separate source
audit. A normal kernel 18 reboot was requested to clear the blocked reader.
SSH did not return after the extra wait. The user entered Fastboot.
Our saved signed kernel 18 image restored USB SSH in a RAM boot. Native
display, audio, desktop, GNSS startup, and protection services pass again.
No kernel RPM or boot partition was changed before this recovery request.

The front clock pin test module compiles for the kernel ABI. It uses the
existing pin function and Linux pin control APIs. It restores the recorded
off-state after sensor identification. The test script checks the complete
pin state, camera I/O supply, controller state, and protection services.
The first clock pin trial stops before power with a pin controller name
error. The corrected native device name is `10840000.pinctrl`. Further
power, ID, and cleanup checks are recorded below.

The Camera startup test finds a missing desktop portal. The GTK portal
package and its main portal dependency are now installed. GStreamer and
PipeWire libcamera backends are also installed. All these packages are
selected by userdata. Wi-Fi is connected and cellular data is disconnected
during package downloads. Camera capture still needs hardware tests.

Camera starts in the normal Wayland session after these package changes.
The portal camera interface responds with `IsCameraPresent=false`. This
confirms the app and portal integration. It does not prove sensor capture.
The startup test ends after twelve seconds and leaves the desktop running.


## Persistent kernel 19 and front camera ID

Signed kernel 19, camera 4, and GNSS 7 are installed. The new normal boot
image uses the signed kernel RPM. Its SHA-256 is
`f0aa9c43fd803b9af5b91f6eaa1b4d004a16b3cd443d70782bb09ae93869b3df`.
A full backup and readback check pass before and after the boot_a update.
Two normal boots pass. Desktop, protected audio, CPU,
charging, modem, GNSS startup, and slot confirmation services pass. No
system service fails. No temporary recovery guard remains. Userdata and
vendor boot are kept.

The front test now enables LDO15S at 1.8 V. AVDD and DVDD status each
report `0x02`, which means voltage ready. Reset is high, and the clock
reports 24.576 MHz. The I2C read still times out until the temporary USI
node includes `samsung,clkreq-on`. The controller receives interrupts
during the failed read. The stock bus pull-ups alone do not fix it.
The earlier test overlay also needed native `USI_MODE_I2C` instead of a
numeric mode that selected SPI. The clock request then fixes the timeout.
No shared PLL, voltage, OTP, or calibration value is changed.

Four front ID checks return IMX355 `0x0355`. Three run in one boot. The
fourth runs after the second normal kernel 19 boot. The test records the
initial pin values, including the different I2C pin state after a fresh
boot. Pin, supply, controller, reset, PMIC output, and protection state
are restored. The driver rejects missing saved pin values. Seventeen
source cases test count, type, and value errors. Camera release 5 includes
this manual test and its temporary overlay. It has no sensor startup.
Rear sensor ID tests pass in the later shared test. Raw capture, CSI, ISP,
and image quality remain open.

The signed GNSS 7 test sends all 45 bytes without a SPI transfer timeout.
The MCU handshake and SSI access pass. One hundred bounded polls receive
no synchronization reply. The module returns a timeout and restores all
three supplies, GPIO, and controller state. Firmware startup and satellite
positioning remain open. The existing runtime check remains unchanged.

GNOME Camera starts with the installed portal and libcamera backends.
The portal returns `IsCameraPresent=false`. This confirms app integration
and the current capture gap. Userdata selects these packages and camera
release 6. Private keys and stock files stay outside the commits.


## Both rear sensor IDs

The rear IMX386 returns `0x0386`. The rear IMX363 returns `0x0363`.
Both separate manual tests pass. A shared helper then repeats all three
sensor ID checks in one boot. Each selected SLG51000 output reports
voltage ready. The IMX363 test checks all five outputs. The helper keeps
factory voltage and calibration values unchanged. Each test restores
pin, supply, reset, controller, and protection state.

The first shared test fails because a second embedded Device Tree array
has insufficient alignment. The fixed generator aligns each array to
eight bytes. All three shared tests then pass. The output validation and
partial cleanup code passes 792 source cases. Saved pin validation passes
17 cases. The existing clock checks pass twelve cases. All five camera
RPM modules compile and link. Camera release 6 includes this shared manual
test. It has no automatic sensor startup.

IMX363 ID access works at the current 24.576 MHz output. This does not
prove that its 24 MHz stream table is correct. Stock uses 26 MHz. Correct
the capture table without changing a shared PLL. All three sensors still
need native CSI transfer, raw capture, ISP, autofocus, and image tests.

## Signed camera 6 installation

Camera release 6 passes [COPR build 11620983](https://copr.fedorainfracloud.org/coprs/build/11620983)
from source commit `158ce36`. Host and phone RPM signature checks pass.
The package is installed on the phone. All three packaged sensor ID tests
pass. Each test restores hardware state and leaves the manual modules off.
The installed files pass RPM verification.

A separate GNSS comparison adds only the native controller clock-request
property to a temporary test node. All 45 startup bytes transfer, but
one hundred polls still return no reply. Supply, GPIO, and controller
restoration passes. This change stays outside the RPM because it does
not fix firmware startup. GNSS 7 and the checked runtime startup remain
installed. No cellular traffic test is used.

The latest battery check reports 80 percent, Good health, 30.2 C, and
charge inhibit. The protected policy timer is active. This confirms the
selected policy at the stop threshold. It does not qualify the 78 percent
restart threshold or temperature limits.

The third normal kernel 19 boot passes with camera 6 installed. All three
packaged ID tests pass again after startup. Desktop, modem, protected
audio, charging, and CPU services remain active. No system service fails.
The final battery check reports 80 percent, Good health, 29.9 C, and
charge inhibit. Camera and GNSS manual test modules remain removed.

The next capture step needs a native GS101 CSI board node. The current
Bluejay kernel Device Tree has no matching CSI node. The imported driver
requires named register resources, bus clocks, a PMU link, and interrupts.
Its power, system MMU, and S2MPU paths need a source audit before use.
Sensor ID access uses I2C and does not test these capture paths. Keep
manual capture separate from the normal sleep power baseline.


## Signed camera 9 capture result

[COPR build 11621171](https://copr.fedorainfracloud.org/coprs/build/11621171)
publishes camera `7.3.0-9` from source commit `075d58c`. Host and phone
signature checks pass. Installation and RPM file verification pass.
The packaged CSI identity test and all three sensor ID tests pass.

The packaged front IMX355 test captures 3280 by 2464 pixels with a
4112-byte line pitch. The frame has 10131968 bytes. The wide-angle IMX386
test captures 4032 by 3016 pixels with a 5040-byte pitch and 15200640 bytes.
Each test passes all 96 Bayer color-bar checks. DMA completes a frame.
The buffer boundary is unchanged. MMU and S2MPU fault status stay zero.
Both capture tests pass again after normal signed-kernel reboot.
No system service fails after protected startup completes.

The native regulator providers report the physical supplies held by the
manual power owner. The test removes these providers and the sensor graph.
It restores reset, pins, clock references, sensor outputs, the I/O supply,
and the initial CSI power state. All 56 saved CSI context values match.
The receiver counts embedded packets as WRONG_CONFIG. This documented
imported-driver behavior remains separate from CRC, ECC, frame size,
overflow, and DMA faults. Embedded metadata needs further qualification.

A separate local IMX363 trial accepts the actual 24.576 MHz clock and
uses the existing full-resolution PLL values. The sensor binds on CSI
link 0 and DMA completes. The trial fails with a frame-height mismatch
and an interrupt flood. It is not a passed capture test or a published
clock fix. Its hardware cleanup passes. No shared PLL rate is changed.

The release 9 checkpoint selected camera 9 for userdata. Camera sources and
hardware settings stay in COPR. GNOME Camera is installed on the phone,
but there is no normal app capture device. Permanent power control,
continuous capture, libcamera processing, ISP, autofocus, and image
quality remain separate work. The CSI domain is active at normal idle.
Its contribution to sleep power has not been measured.

No userdata or vendor image was flashed. No scene image, proprietary
blob, SSH key, location, SIM record, or phone number was published.

## Signed camera 11 capture result

[COPR build 11621276](https://copr.fedorainfracloud.org/coprs/build/11621276)
publishes camera `7.3.0-11` from source commit `1333a65`. Host and phone
signature checks, installation, and RPM file verification pass. All three
packaged capture tests pass before and after normal kernel 19 reboot.
CSI identity and repeat power transitions also pass. No system service
fails after protected startup.

The front and wide-angle tests retain all 96 Bayer color-bar checks.
The main IMX363 test captures a nonempty 4032 by 3024 RAW10 frame on link 0.
Its line pitch is 5040 bytes. Its frame has 15240960 bytes. Frame DMA,
buffer boundary, MMU and S2MPU checks pass. All 56 saved CSI context values
and the initial power state are restored. Supply, pin, clock, controller,
and temporary node cleanup pass. Image quality is not checked.

The main sensor now accepts the actual 24.576 MHz input clock. Its existing
full-mode PLL values give a 685.056 MHz DDR link. Only this four-lane mode
is exposed at the new clock. The sensor INCK field is set after the mode
table. No shared PLL, voltage, or OTP register is changed. The native
regulator providers report the physical supplies held by the manual owner.

The main built-in pattern still causes a frame-height mismatch and an
interrupt flood. The main frame test disables that pattern with the native
V4L2 control. Error checks remain active. Permanent sensor power control,
continuous capture, Camera app integration, ISP, autofocus, and image
quality remain open. No new sensor starts automatically.

Release 10 also corrected CSI protection-service checks. Each service must
be active. A combined `systemctl is-active` command could pass when only
one listed service was active. Five regression cases check this behavior.

Userdata requires camera 11 for future images. Driver sources and hardware
settings remain in COPR. The phone keeps its existing userdata and vendor
images. The latest battery check reports 80 percent, Good health, 28.7 C,
and charge inhibit. All checked protection services remain active.

## Further GNSS startup comparison

A local comparison sends the 32-byte autobaud sequence in one 35-byte SPI
transfer. Signed kernel 19 completes this transfer. The MCU wake handshake
passes on its first poll. All 45 startup bytes are sent. One hundred receive
polls still return no synchronization reply. The timeout is the BBD reply
deadline. It is not a SPI transfer timeout.

All three supplies, GPIO values and directions, and controller state are
restored. Both manual modules are removed. No system service fails. The
comparison stays outside the RPM because it does not fix startup. GPS
firmware startup, useful payloads, Linux GNSS integration, and satellite
positioning remain open. No cellular traffic or location test was run.

## Continuous camera capture and image processing

All three sensors pass 20 full-size RAW buffers per session. Front and
wide-angle tests check 1920 Bayer samples per sensor. Main rear tests
check frame size and nonempty data. Tests check increasing sequence and
timestamp, payload size, buffer guards, and MMU and S2MPU fault status.
All supplies, pins, controllers, and 56 saved CSI values are restored.

Fedora libcamera lacks a `gs101-csis` simple pipeline match. The private
patch adds this driver and software image processing. A smaller front
sensor mode causes a CSI frame error. The patch selects the tested full
sensor modes and scales preview frames in software. All three sensors
pass three 640 by 480 RGB frames and three GStreamer preview buffers.
No fault check is disabled.

The private library package supplies PipeWire and WirePlumber service
settings. Both processes need the patched library because WirePlumber
loads the camera monitor. A normal-user test receives preview frames.
The desktop camera portal returns `IsCameraPresent=true` during the
bounded session. This proves discovery and user access. It does not
prove a photo from GNOME Camera.

Camera release 15 corrects the Fedora GStreamer dependency to
`gstreamer1`. The manual power session has a 30-second limit. No sensor
starts automatically. Automatic power control, normal Camera app capture,
focus, image color, exposure, and sleep power remain open.

## GNSS stream decoder and version reply

The old decoder lost frame and escape state after each SSI read. It also
returned at the first packet, so an ACK could hide a following reply.
The new decoder keeps state across reads and checks every complete frame.
It checks length, CRC, escaping, and sequence fields. Overlong and invalid
frames are rejected. The source passes 49 synchronization cases and nine
SSI cases.

The receiver replies can arrive in 26-byte and 7-byte parts. The corrected
parser returns valid synchronization and version replies. Five diagnostic
power cycles and three clean source cycles pass. The signed GNSS 8 and
runtime 37 startup test also passes. Public version fields are:

| Field | Value |
| --- | --- |
| ASIC | `0x4776a00c` |
| ROM | `0x063c3b05` |
| Patch | `0` |

All GPIO, supply, pin, and controller settings are restored. The three
GNSS supplies are disabled after cleanup. Read-only diagnostic register
requests were used locally to confirm transport; they are not in the
published driver. No firmware is uploaded. Linux GNSS, GPS service
integration, and a satellite fix remain open. No cellular test is run.

## Signed camera and GNSS checkpoint

Host and phone signature checks pass for these RPMs. The installed camera
15 scripts pass all three continuous sensor tests. A further normal-user
GStreamer and portal test passes. The signed GNSS 8 and runtime 37 startup
and version test passes twice. RPM file verification passes.

| Package | Version and release | Signed COPR build |
| --- | --- | --- |
| `pixel6a-camera` | `7.3.0-15` | [11621481](https://copr.fedorainfracloud.org/coprs/build/11621481) |
| `pixel6a-libcamera` | `0.7.2-2` | [11621458](https://copr.fedorainfracloud.org/coprs/build/11621458) |
| `pixel6a-gnss` | `7.3.0-8` | [11621451](https://copr.fedorainfracloud.org/coprs/build/11621451) |
| `pixel6a-runtime` | `1.0-38` | [11621495](https://copr.fedorainfracloud.org/coprs/build/11621495) |

The builder requires camera 15 and runtime 38 for future userdata images.
The driver sources and hardware configuration stay in COPR. Kernel 19
and the existing boot, userdata, and vendor boot partitions are kept.
No cellular traffic, SMS, call, or position test is run. No device key,
proprietary blob, calibration file, or camera frame is added to Git.

Normal reboot passes with these four signed updates and kernel 19.
The desktop, modem, GNSS startup, slot confirmation, SSH, and each
protection service are active. No system service fails. All three camera
capture tests, the normal-user portal test, and the GNSS startup and
version test pass again after reboot. Temporary camera and GNSS modules
are removed after the tests. No sensor is left powered by a test.

## Camera app save directory and remaining PipeWire gap

GNOME Camera reaches its capture action. The fresh account has no XDG
Pictures directory because `xdg-user-dirs` is absent. Runtime 38 adds
this dependency and runs `xdg-user-dirs-update` at desktop startup.
The standard tool creates the user directories and preserves existing
choices. Signed runtime 38 passes installation, file verification, and
GNSS startup and version tests.

After the directory is created, Camera reports that its viewfinder is
not READY. WirePlumber exposes the RAW V4L2 camera node. Direct libcamera
and GStreamer capture pass; normal Camera app capture remains open.
Portal presence alone does not prove processed PipeWire video. No test
photo is retained or published. All sensor state is restored.

## Camera app capture result

The three bounded Camera app tests pass with signed camera 15,
libcamera 0.7.2-2, and runtime 38. WirePlumber is restarted after the
complete sensor graph is present. Camera uses the existing desktop Mesa
and Cairo settings. Each test captures one JPEG and decodes it through
GStreamer. The front and wide-angle sensors use color bars. The main
rear sensor uses scene data. All test images are removed.

| Sensor | JPEG size | Result |
| --- | --- | --- |
| Front IMX355 | 108825 bytes | Capture and decode pass. |
| Rear wide-angle IMX386 | 96979 bytes | Capture and decode pass. |
| Rear main IMX363 | 1332047 bytes | Capture and decode pass. |

Each session then passes 20 RAW buffers. Camera exits before WirePlumber
is stopped for module removal. WirePlumber is restarted after hardware
cleanup. Supplies, pins, controllers, and all 56 saved CSI values are
restored. MMU and S2MPU fault checks pass.

The earlier longer app test reached the 30-second power limit and left
a monitor reference on the CSI module. Stopping WirePlumber released the
reference. Checked cleanup then restored all saved state. The shortened
three-sensor tests pass within the limit. This recovery is not an
automatic startup policy.

Automatic sensor power and graph discovery remain open. Restarting the
monitor after graph creation changes the result. Inspect graph publication
and hotplug handling before adding permanent camera startup. Image color,
exposure, autofocus, and camera sleep power still need validation.

Final normal boot with runtime 38 passes. The desktop, protected audio,
CPU guard, charging timer, GPS startup, slot confirmation, modem, and
SSH are active. The standard Pictures path is available. GNSS startup
and version reads pass after this reboot. Camera test modules are absent.
The COPR source and result documentation are committed and pushed.

## Camera graph publication and removal

The driver published its media device before the sensor graph was
complete. A camera monitor started at this point did not provide a ready
viewfinder. Camera 16 now publishes the media device after the sensor
links and subdevice nodes are ready.

A second fault held the CSI module after a successful capture. The simple
libcamera pipeline did not register camera removal. WirePlumber kept
open references to the removed media and video nodes. Private libcamera
0.7.2-3 adds the standard removal handler for GS101. The driver removes
the media graph and RAW video node before sensor power-off. The packaged
stream test allows up to three seconds for asynchronous monitor cleanup.

The locally compiled pair passes the front, rear wide-angle, and rear
main Camera app tests. Each sensor saves one JPEG and passes GStreamer
decode and 20 RAW buffer checks. WirePlumber keeps PID 11357 across all
three sessions. No monitor restart or stop is needed between tests.
Module removal, supply and pin restoration, controller restoration,
and all 56 saved CSI values pass. MMU and S2MPU fault status remain zero.
All test images are deleted.

The first local library copy retained development search paths. The
image-processing worker then failed to start. The normal Meson install
step removes these paths. The installed local library passes the tests.
This test setup fault is separate from the two camera driver faults.

COPR source commit `2c013a4` contains both fixes. Signed camera build
[11621570](https://copr.fedorainfracloud.org/coprs/build/11621570) and
private libcamera build
[11621569](https://copr.fedorainfracloud.org/coprs/build/11621569) passed. Signature checks and installation passed. The signed repeat
results below replace the earlier pending status.

Automatic sensor power remains open. The manual PMIC module holds the
selected sensor supplies for at most 30 seconds. Its temporary regulator
provider has no enable or disable operation. Normal app startup needs a
native SLG51000 supply provider and complete sensor and CSI power control.
Keep factory voltages fixed. Check partial-failure cleanup, shared supply
ownership, power-off after the last stream, and idle power before startup.
No always-powered camera service is added.

## Signed camera repeat and sensor lifetime fault

Both camera 16 and private libcamera 0.7.2-3 COPR builds pass. Host and
phone signature checks and RPM file checks pass. The signed front and
wide-angle Camera app tests save and decode JPEGs. An initial combined
test switches RAW format before PipeWire completes stream cleanup.
A bounded stop wait corrects this test race.

The next wide-angle repeat passes 20 RAW buffers but faults during
sensor removal. The kernel reports a use-after-free in `subdev_close`.
IMX386 sensor state is freed when its I2C client is removed. The camera
monitor still has open subdevice files. A later close accesses the freed
state. Camera 16 is not a completed cleanup checkpoint.

The monitor stop also fails after this fault. Protection services stay
active. A normal reboot restores both SSH paths. The new boot ID is
`62a6fcdc-f77e-485f-b8d4-b44f376a728a`. No recovery timer is added.

Camera 17 retains IMX363 and IMX386 state with a driver reference and a
registered subdevice reference. Final control and state cleanup waits
for both references. Kernel 20 adds the same fix for IMX355. It clears
the V4L2 device-node pointer before the final release callback. That
callback can free the sensor, so the core must not write the pointer
again after the callback returns.

All three sensor drivers compile. Tests of the actual callbacks pass
both release orders, failed probe cleanup, and repeated registration.
The V4L2 callback order test passes. Both patches apply to the exact
package sources. COPR source commit `c9f57ec` is pushed. Kernel build
[11621634](https://copr.fedorainfracloud.org/coprs/build/11621634) is in
progress. Camera 17 will build after its development package is ready.
Signed installation, boot, and repeat capture tests are still required.

## Signed lifetime fix ready for the device test

Kernel 20 build
[11621634](https://copr.fedorainfracloud.org/coprs/build/11621634) and
camera 17 build
[11621635](https://copr.fedorainfracloud.org/coprs/build/11621635) pass.
Host and phone RPM signature checks pass. Both packages are installed.
Kernel image and module file verification passes. Only the generated
module index files differ after depmod. Camera and private libcamera
file verification passes. All four protection and SSH services are active.

The standard `make boot` command builds kernel 20. Header version 4,
OS version 17.0.0, patch level 2026-12, legacy LZ4, PARTLABEL=userdata,
and AVB checks pass. The previous boot image is saved.

The phone still runs kernel 19 from boot_a. Kernel 20 is not yet a
verified boot checkpoint. The next step needs manual Fastboot entry,
then a RAM boot and repeated capture and removal tests for all three
sensors. Keep userdata and vendor boot. Do not claim the lifetime fix
is qualified until these tests pass.

## Kernel 20 RAM boot and repeated camera tests

The running kernel matches the installed kernel 20 image. RAM boot ID is
`301caff3-d35d-4128-b14a-81fb8582cc71`. Phosh, Wi-Fi routing, modem,
GNSS startup, audio, and protection services pass. No system job remains.
Bluetooth startup took about 42 seconds before the desktop started.

Each of IMX355, IMX386, and IMX363 passes two Camera app sessions.
The six JPEG files pass GStreamer decode and are removed. All 120 RAW
buffers pass sequence, timestamp, size, and memory guard checks.
Front and wide-angle pattern samples pass. Main scene capture remains
an image-quality check for the owner.

One WirePlumber process, PID 2180, serves all six sessions. Its restart
count stays zero. Camera and CSI module removal and supply, pin,
controller, and all 56 CSI state restoration checks pass. No camera
node remains. MMU and S2MPU fault status stay zero. No kernel fault or
failed system service is found. GNSS startup and version checks pass
again and restore GPIO and supply state.

The first final-check command used an incorrect helper file name.
The capture tests had all completed. Running the same final-check source
through SSH completes the node-removal and GNSS checks. This is a test
command error and does not require another capture run.

Kernel 20 boot_a installation and normal boot verification are next.
The builder now selects kernel 20 and camera 17 for future images.
Automatic camera power, focus, image tuning, and sleep power stay open.

## Persistent kernel 20 normal boot checkpoint

The tested image is flashed to boot_a. Slot a is active. Userdata and
vendor boot are kept. The full 64 MiB boot_a readback matches the image.
Normal boot ID is `43d9f393-f5d4-4abc-9b76-6d3ddfacf175`.
The running kernel matches the signed installed kernel 20 image.

Phosh, Wi-Fi routing, modem, audio, GNSS startup, slot confirmation,
and protection services pass. All three packaged camera tests pass
again. Each sensor captures 20 RAW buffers, three libcamera RGB frames,
and three GStreamer preview buffers. Each sensor then passes a Camera
app JPEG capture and decode plus 20 further RAW buffers.

WirePlumber keeps PID 2138 with zero restarts. No camera node or
temporary module remains. Supply, pin, controller, CSI state, memory
guard, MMU, and S2MPU checks pass. No kernel fault or failed system
service is found. GNSS version and state restoration pass again.
Installed camera and private libcamera files pass RPM verification.
All test photos are deleted.

This completes the sensor lifetime and camera monitor cleanup update.
Kernel 20 and camera 17 are persistent on the phone. Future fresh image
builds select these releases. The old host userdata image is kept.
Automatic sensor power, autofocus, image tuning, and sleep power remain
open. Front and wide-angle tests use sensor color bars. Main capture
uses scene data. No physical image-quality result is claimed.
