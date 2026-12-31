# Pixel 6a driver checks

See the [unattended review](unattended-driver-review.md) for the
30 December 2026 device tests, RTC and GNSS fixes, and remaining work.
The image checkpoints below keep their original package versions.

## Current power result and remaining work

The suspend target is 20 to 50 mA. The latest complete thirty-minute
USB-free test uses normal signed kernel 25, power 6, and runtime 55.
It measures 144.00 mA / 583.31 mW. Timekeeping is suspended for 99.91
percent of the interval. The earlier CPD RAM test measures 119.99 mA /
488.28 mW. These records are not a controlled comparison. The target
is not reached. See the [full power result](idle-power-investigation.md#signed-kernel-25-thirty-minute-power-test).

RTC wake, Wi-Fi, modem registration, and all six domain restoration
checks pass. Front and main cameras each capture three buffers after
wake. Protection services pass, and no systemd unit fails. The checked
kernel journal has no crash, Wi-Fi trap, or storage failure.

The tested normal image is flashed to boot_a. All six loaded power
modules match the signed RPMs. The standard kernel guard is restored.
SICD preparation, memory-request ownership, and GPU power-domain control
remain open. GPU software runtime suspend does not prove domain power-off.
Keep freeze. Do not infer a component's power use from its counter alone.
The builder requires runtime 55 for protected TPU startup.

## Signed WLAN checkpoint, 31 December 2026

Signed kernel 22, Wi-Fi 12, runtime 54, and power 5 pass normal boot.
Kernel and slot checks pass. WLAN-only L1 starts automatically and the
driver reports L1.2. Modem L1 stays off, with zero L1 sequence counts.
Phosh, Wi-Fi, modem registration, and protection services pass. All five
unused domains are off. No system service fails. The original packaged
kernel guard is restored. No userdata or vendor image is flashed.

The signed thirty-second RTC test passes with 28.261 seconds of
timekeeping suspended. The alarm clears, Wi-Fi returns, and all five
domains restore context. WLAN L1 remains enabled. Modem L1 stays off.
USB is connected. This test confirms function, not battery power.

The earlier matched USB-free RAM pair measures 0.486 W with WLAN L1 on
and 0.772 W with it off. The 0.286 W saving is a single ten-minute pair.
Repeat longer matched tests before the final power budget.

A separate read-only ACPM RAM diagnostic passes a two-minute RTC wake.
Each core records about 119 seconds of completed firmware power-down
time. Cluster counters do not advance. SoC and MIF sleep records remain
zero. An AoC MIF assertion has no recorded release at either boundary.
Cluster preparation and AoC memory requests are the next source checks.
USB stays connected for this diagnostic. It does not measure power.
The private diagnostic is absent after the signed normal boot.

## WLAN L1 RAM test, 31 December 2026

Signed Wi-Fi 12 adds a WLAN-only selector for experimental L1 control.
COPR build [11633167](https://copr.fedorainfracloud.org/coprs/build/11633167)
passes. Signature, installation, and loaded module note checks pass.
All 21 exported PCIe symbol CRCs match Wi-Fi 11.

The private kernel changes only four WLAN DT properties. All 9423 core
symbol CRCs match signed kernel 21. The image uses this builder's ramdisk.
It runs from RAM. No boot, userdata, or vendor partition is flashed.

With L1 disabled, thirty-second RTC tests pass with Wi-Fi on and off.
With WLAN-only L1 enabled, Wi-Fi reconnects. The driver reports L1.1
before sleep and L1.2 after wake. The on and off RTC cycles last 30.245
and 29.589 seconds. Both alarms clear and Wi-Fi returns. All five domains
restore context and return to off. No checked kernel, Wi-Fi, UFS, or PHY
fault occurs. The modem stays registered. Its L1 policy stays disabled
and its L1 sequence counts stay zero. Both native cameras then capture
three buffers. Sensor supplies return to idle. No photo file is saved.

USB stays connected for these functional tests. The later USB-free pair
measures the power saving. Normal signed boot and automatic L1 startup
remain unqualified.
The temporary kernel guard retains the original signed image check.
Raw test records stay in the ignored build tree.

Kernel 22 source packages this tested DT change in COPR commit `9ad3794`.
Fresh RPM preparation and all existing kernel source checks pass. Signed
build [11633239](https://copr.fedorainfracloud.org/coprs/build/11633239)
passes. RPM signatures pass. Its DT matches the RAM image, and all 9423
core symbol CRCs match. The builder now requires kernel 22. Its separate
rootless boot build and image checks pass. Normal boot remains pending.
Its L1 default stays off.

## Signed TNR startup, 31 December 2026

Signed power 5 and runtime 53 pass normal boot with kernel 21 and Wi-Fi
11. GDC, MCSC, BO, G3AA, and TNR are off through one protected startup
service. The installed kernel and slot checks pass. Phosh, modem
registration, Wi-Fi, cameras, audio, and protection services pass. No
system service fails. Both RPM signatures pass on the device.

TNR uses all 53 public saved registers. It retains both conditional QCH
writes and reads their condition through the existing OTP regmap. The
current phone correctly takes the non-matching branch. No OTP write or
second register mapping is added. Missing devices, regmaps, read failures,
and failed write checks reject the request. The shared callback restores
power and the full saved context after a failed pre-off step.

Five providers pass 55 callback and error-path cases. Separate tests use
the actual TNR condition functions and cover partial-write restoration.
Runtime passes 22 startup and restoration cases. TNR passes six controlled
device cycles and front/main capture while off. Its local thirty-second
RTC test restores all context and returns TNR to off.

The signed thirty-second RTC cycle lasts 29.991 seconds. Timekeeping is
suspended for 28.264 seconds. Every domain restores context and returns
to off. The alarm is cleared and Wi-Fi returns. USB stays disconnected.
The signed five-domain checkpoint passes two ten-minute USB-free tests.

| Wi-Fi | Average current | Average power | Cycle time | Timekeeping suspended |
| --- | --- | --- | --- | --- |
| On | 216.0 mA | 0.864 W | 600.006 seconds | 598.502 seconds |
| Off | 155.9 mA | 0.624 W | 600.227 seconds | 598.894 seconds |

Both logind sleep notices and same-boot RTC wake pass. Every domain
restores its complete context and returns to off. The alarm clears and
Wi-Fi returns. No checked kernel, Wi-Fi, UFS, or PHY fault occurs.
Timer IRQ rates are 1.58 and 1.97 per second. Every CPU
records accepted sleep entries. Protection stays active. The modem stays
registered. No cellular data, SMS, or call test is run.
Both native cameras then capture three buffers. Sensor supplies return
to idle. All five domains stay off. No photo file is saved.

The Wi-Fi radio and PCIe-link difference is
60.1 mA / 0.240 W. The remaining
0.624 W floor is still high. These are single gauge samples.
A one-milliampere-hour counter step changes a ten-minute estimate by
about 6 mA. Temperature and charge differ from the earlier three-domain
pair. Do not assign the version difference to one driver. Repeat matched
thirty-minute tests before the final power budget.

Power 5 and runtime 53 signed builds are
[11632192](https://copr.fedorainfracloud.org/coprs/build/11632192) and
[11632193](https://copr.fedorainfracloud.org/coprs/build/11632193).
COPR source commit is `e68b855`. New userdata images require runtime 53.
The standard rootless `make build` passes. The 3 GiB filesystem, package
versions, startup presets, matching kernel, and image ownership pass.
A repeated build skips all three images. No userdata or vendor image
is flashed during these tests.

## Signed G3AA startup, 31 December 2026

Signed power 4 and runtime 52 pass normal boot with kernel 21 and Wi-Fi
11. GDC, MCSC, BO, and G3AA are off through one protected startup service.
The installed kernel and slot checks pass. Phosh, modem registration,
Wi-Fi, cameras, audio, and protection services pass. No system service
fails. The temporary G3AA prototype is gone after reboot.

| Wi-Fi | Requested time | Cycle time | Timekeeping suspended |
| --- | --- | --- | --- |
| On | 30 seconds | 29.616 seconds | 27.979 seconds |
| Off | 120 seconds | 120.083 seconds | 118.781 seconds |

Each RTC test restores all four contexts and returns every domain to off.
The alarm is cleared and Wi-Fi returns. USB is disconnected. These short
functional tests do not give a useful battery-power estimate.

Power 4 and runtime 52 signed builds are
[11631652](https://copr.fedorainfracloud.org/coprs/build/11631652) and
[11631654](https://copr.fedorainfracloud.org/coprs/build/11631654).
Both RPM signatures pass on the device. COPR source commit is `92eca43`.
The builder requires runtime 52 for new userdata images. The standard
rootless `make build` passes. The 3 GiB filesystem, startup presets, and
package versions pass. Its kernel matches boot.img. All images belong to
the invoking user. A repeated build skips all three files. No userdata or
vendor image is flashed.

## USB-free power pair, 31 December 2026

Signed kernel 21, Wi-Fi 11, power 3, and runtime 51 pass two ten-minute
USB-free RTC tests. GDC, MCSC, and BO stay off. G3AA is not loaded during
this pair.

| Wi-Fi | Average current | Average power | Cycle time | Timekeeping suspended |
| --- | --- | --- | --- | --- |
| On | 227.8 mA | 0.929 W | 600.456 seconds | 599.058 seconds |
| Off | 168.1 mA | 0.684 W | 599.523 seconds | 598.222 seconds |

Both logind sleep notices pass. The RTC wakes the same boot and its alarm
is cleared. All three domains restore context and return to off. Every
CPU records two or three accepted sleep entries. Timer IRQ rates are
1.68 and 1.78 per second. No checked kernel, Wi-Fi, UFS, or PHY fault
occurs. Wi-Fi returns. Protection services remain active. The modem stays
registered, with no active call or connected data bearer.

The difference is 59.7 mA and 0.245 W. It estimates the combined Wi-Fi
radio and PCIe-link share under these conditions. About 74 percent of the
Wi-Fi-on power remains with Wi-Fi off. The remaining 0.684 W floor is
still high. This test uses freeze, not full suspend-to-RAM.

These are single gauge samples. Charge-counter losses are 38000 and
28000 microampere-hours. Temperature falls from 27.7 C to 26.2 C in the
on arm, and from 26.5 C to 25.2 C in the off arm. Start temperature and
charge differ from the older kernel 20 pair. Do not assign the difference
between versions to one driver. A one-milliampere-hour counter change
affects a ten-minute estimate by about 6 mA. Repeat matched thirty-minute
tests for the final power budget. Raw records stay in the ignored
`build/night/power-usbfree51/` directory.

G3AA then passes six controlled power cycles. Both native cameras capture
three buffers while it is off. Thirty-second RTC wake restores all 21
saved registers and returns it to off. The test restores its held-on
state at completion. Power 4 and runtime 52 add the tested source.
Signed installation and normal boot remain the next checks.

## Persistent sleep fixes, 31 December 2026

Signed kernel 21, Wi-Fi 11, runtime 51, and power driver 3 pass normal
boot. Slot a and the installed kernel match pass. Phosh, modem registration,
Wi-Fi, cameras, audio, and protection services are active. No system
service fails. The packaged kernel guard remains active.

GDC, MCSC, and BO use complete public context tables with 43, 50, and 17
saved registers. Each domain passes six controlled power cycles and both
native camera captures while off. Shared callbacks pass 33 local
error-path cases. Runtime passes 17 startup and rollback cases. One
protected startup service verifies all modules before power changes. A
later failure attempts every earlier changed domain restoration. No
resident process is needed.

Signed power 3 and runtime 51 builds are
[11624426](https://copr.fedorainfracloud.org/coprs/build/11624426) and
[11624434](https://copr.fedorainfracloud.org/coprs/build/11624434).
All three domains are off after normal boot. The following RTC repeats pass:

| Wi-Fi | Requested time | Cycle time | Timekeeping suspended |
| --- | --- | --- | --- |
| On | 30 seconds | 29.533 seconds | 27.871 seconds |
| Off | 120 seconds | 119.635 seconds | 118.308 seconds |
| On | 600 seconds | 599.519 seconds | 598.155 seconds |

The ten-minute repeat records two accepted sleep entries on every CPU.
The timer IRQ change is 996, or 1.66 per second over the cycle. No checked
kernel, Wi-Fi, UFS, or PHY fault occurs. Each domain restores its full
context and returns to off. The alarm is cleared, Wi-Fi returns, and no
service fails.

Both native cameras capture three buffers after the final repeat. No extra domain transition occurs
during capture. GNSS chip-version reads and three GPU shader checks pass.

The standard `make build` produces a checked 3 GiB userdata image with
runtime 51 and power 3. Its filesystem, startup presets, and package
versions pass. Its kernel matches boot.img. All three images belong to
the invoking host user. `make build` then skips the existing files.
No userdata or vendor image is flashed during these driver tests.

USB stays connected for the functional repeats in this section. The
separate USB-free pair above measures the combined changes. Next, qualify
WLAN I/A, L1 substates, cluster power control, and further unused domains.
Keep automatic suspend disabled.

## Matched sleep power tests, 31 December 2026

Signed kernel 20 and Wi-Fi 10 pass both ten-minute USB-free RTC tests.

| Wi-Fi setting | Average current | Average power | Timekeeping suspended |
| --- | --- | --- | --- |
| Off | 192.0 mA | 0.778 W | 598.51 seconds |
| On | 276.0 mA | 1.108 W | 598.59 seconds |

The difference is 84.0 mA and 0.330 W. About 0.778 W remains with Wi-Fi
off. Both alarms fire and are cleared. Wi-Fi and service checks pass.
There are no checked kernel faults. These are single gauge samples.
Repeat longer matched tests before assigning an exact power budget.

The revised scan preparation fix passes a requested-scan thirty-second
RTC test. Signed Wi-Fi 11 from COPR build 11623465 is installed and
verifies. Normal boot validation remains open. The power pair used Wi-Fi
10 and does not measure a power change from the scan fix.

The CPU source already contains GS101 preparation. Its no-IRQ callback
skips that preparation in freeze. Read-only samples show zero hints and
all CPU status bits on at the long sleep-gap start boundaries. A checked
RAM image tests the existing preparation path for freeze behind an option
that is off by default. The module ABI is unchanged. RAM boot and power
validation remain open. Keep automatic suspend disabled.

## Ten-minute sleep power checkpoint

On 30 December 2026, signed kernel 20, camera 25, runtime 47, and RTC 4
pass a 599.626-second USB-free suspend-to-idle cycle. Both logind notices
pass. The RTC alarm event and IRQ each increase once. The boot ID stays
unchanged. The alarm is cancelled and empty after the test. The temporary
test timer is removed.

| Measurement | Result |
| --- | --- |
| Battery charge | 81% before, 80% after |
| Charge-counter loss | 44000 microampere-hours |
| Mean voltage | 4.029 V |
| Coarse average current | 264.2 mA |
| Coarse average power | 1.064 W |
| Temperature | 31.3 C before, 28.6 C after |
| CLOCK_MONOTONIC change | 1.671 seconds |
| Timekeeping suspended | 597.954 seconds |
| ARM timer IRQ change | 1637, or 2.73 per second over the cycle |

The current estimate includes preparation and resume. This is one gauge
sample. It does not give a controlled comparison or prove deep hardware
sleep. Power remains high. The earlier five-minute sample gave 1.08 W;
the earlier clean WFI RAM test gave 0.89 W over 45 minutes. Package versions,
temperature, and test duration differ between these samples.

Accepted PSCI sleep counters stay at zero. The failed-entry storm does not
return. No checked kernel, Wi-Fi, UFS, PHY, modem, PCIe transport, or camera
fault is found. Three Wi-Fi endpoint notices report a missing
`sarconfig.info` file after resume. Keep this notice in the Wi-Fi work list.
It is separate from modem transport errors.

Both native camera sensors are idle before and after sleep. CSI runtime
state is suspended after resume. The graph stays registered. Protection
services and Wi-Fi SSH pass. CPU guard and WirePlumber have no restart.
Package and kernel verification pass. No system service has failed.

Next, audit retained device power and the GS101 PSCI entry prerequisites.
Keep the tested protection, Wi-Fi D0, and modem settings. Test each safe
candidate in a matched ten-minute pair. Keep automatic suspend disabled.
See the [idle power investigation](idle-power-investigation.md) for the
Wi-Fi-off resume fix, hardware-status tests, and diagnostic commands.

## Wi-Fi resume fix, 31 December 2026

Signed Wi-Fi 10 from COPR test build 11623401 fixes resume when Wi-Fi is
already off before sleep. Six diagnostic phase tests pass with Wi-Fi on
and off. Full RTC wake passes on the diagnostic kernel and installed
kernel 20. The installed-kernel cycle takes 29.59 seconds. Wi-Fi reconnects,
the alarm is cleared, and no services fail. The fix survives reboot.

Two diagnostic Wi-Fi-on attempts reject sleep with an active scan wake
lock. The scan preparation fix then passes an active-scan RTC test.
Signed Wi-Fi 11 is installed and starts on the checked RAM kernel.
Its normal installed-kernel boot check remains open.

Matched USB-free ten-minute tests with signed Wi-Fi 10 give 192.0 mA
with Wi-Fi off and 276.0 mA with Wi-Fi on. About 0.778 W remains with
Wi-Fi off. These are single samples. Source changes are committed and pushed to the main COPR repository.

The CPU preparation RAM test passes RTC wake after 30.283 seconds.
Each CPU records two accepted sleep entries; the earlier power pair
records zero. CPU PM gap starts now have C2 hint 1. A two-minute repeat
also passes RTC wake and records accepted entries on all eight CPUs.
No checked Wi-Fi, UFS/PHY, or kernel fault occurs. USB-free power
measurement remains open. The CPU change is not yet installed in the
persistent kernel.

## Latest signed-package tests

On 30 December 2026, signed kernel 18, RTC 4, MFC 3, GStreamer 4, and
runtime 36 pass further tests with USB disconnected. RTC sleep cycles
of 60.3 and 299.9 seconds wake automatically. H.264, HEVC, VP8, and VP9
each retain decoder state across a further RTC sleep cycle and then
deliver 300 frames.
H.264 High, HEVC Main, and HEVC Main 10 pass 4K frame and pixel checks.
Video Player starts in Wayland and uses the native decoder. Physical
playback quality remains untested in this update.

An immediate repeat of sleep fails because the Wi-Fi scan wake lock is
active. The codec sleep and wake commands complete. The three remaining
codec tests pass with a twenty-second quiet interval before sleep.
This test interval does not fix the scan and suspend race. Keep this
failure in the Wi-Fi work list. No IRQ or wake lock is bypassed.

Fifty further GPU runs pass all 150 shader and pixel checks at 151 MHz.
The camera audit still finds no exact 24 or 26 MHz clock parent.
GNSS firmware startup, dynamic GPU rates, physical
thermal response, and battery threshold tests remain open.

Sleep power remains an open issue. A 299.871-second USB-free cycle uses
22000 microampere-hours from the gauge. The coarse whole-cycle estimate
is 264 mA and 1.08 W. It includes preparation and resume and is one sample.
It does not give a controlled comparison or prove deep hardware sleep.
Keep automatic suspend disabled. Track this issue with the Wi-Fi scan
and suspend collision and the remaining CPU sleep work.

Partial driver support can affect sleep power and wake. This remains a
possible cause. It is not a confirmed cause for each driver. Record loaded
modules, active services, regulator state, and wake sources for each power
test. Keep camera and GNSS firmware tests separate from the power baseline.
Check power again after each new driver becomes active.

## Camera and GNSS coverage work

Signed kernel 20, camera 17, private libcamera 0.7.2-3, GNSS 8, and
runtime 38 are installed. Host and phone signature checks pass.
Kernel image and module files pass verification. Only generated module
index files differ after depmod. The standard `make boot` command and
all boot image checks pass.

Kernel 20 passes RAM boot. Each sensor passes two bounded Camera app
sessions, two JPEG captures and decodes, and 40 RAW buffers. One
WirePlumber process serves all six sessions with no restart. No camera
node or temporary camera module remains. Hardware restoration, GNSS
startup, and protection checks pass. No kernel fault or failed system
service is found. Kernel 20 is now installed in boot_a. Its full
partition readback matches the image. Normal reboot passes. The
packaged tests and one Camera app session per sensor pass again.
Each normal-boot sensor test checks 40 RAW buffers, three RGB frames,
three GStreamer preview buffers, and one JPEG. WirePlumber has no
restart. Hardware restoration and GNSS startup pass after capture.

| Driver | Completed work | Remaining checks |
| --- | --- | --- |
| Front IMX355 | Native startup, app capture, and idle power pass. The user confirms upright live preview, app reopen, photos, video, and QR scanning. | Exposure, image color, and sleep power. |
| Rear wide-angle IMX386 | Captures 20 full-size RAW10 color-bar buffers and processed preview frames. All 1920 Bayer sample checks pass. | Automatic sensor power, exposure, image color, and sleep power. |
| Rear main IMX363 | Native startup passes 20 full-size RAW10 scene buffers, RGB, GStreamer, and Camera app JPEG capture. Front/main app switching passes with checked power handoff. The user confirms upright live preview. | Autofocus, image quality, and sleep power. The built-in pattern has a frame-height mismatch. |
| GS101 CSI | Continuous capture, buffer boundaries, MMU and S2MPU fault checks pass. Tests restore all supplies, pins, controllers, and 56 saved context values. | Embedded metadata and permanent power control. |
| Camera processing | Private libcamera provides GS101 software image processing. PipeWire exposes front and main cameras. App JPEG capture, decode, and repeated switching pass. | Wide-angle native startup and image tuning. Software processing has no private calibration. |
| BCM47765 GNSS | BBD decoding now keeps frame state across SSI reads and processes ACK and version frames. CRC-valid replies identify ASIC `0x4776a00c` and ROM `0x063c3b05`. Repeated startup tests restore all hardware state. | Firmware loading, Linux GNSS interface, GPS service integration, and a satellite fix. No position test has passed. |

GNOME Camera, the GTK desktop portal, and Fedora GStreamer and PipeWire
libcamera backends are installed. Front and main cameras use native startup.
Wide-angle camera power remains manual. A bounded manual session stops
after at most 30 seconds. The main sensor pattern stays disabled.

Signed camera 16 exposed a sensor lifetime fault during removal.
Kernel 20 and camera 17 retain sensor state until the last subdevice
file closes. The repeated signed device tests pass. The V4L2 core
clears its device-node pointer before the final release callback.
Automatic sensor power remains open. No test photo is kept.

Run the packaged tests after protected startup:

```sh
python3 /usr/libexec/pixel6a/camera-stream-test.py imx355
python3 /usr/libexec/pixel6a/camera-stream-test.py imx386
python3 /usr/libexec/pixel6a/camera-stream-test.py imx363
/usr/libexec/pixel6a/gnss-check.sh --startup
```

The GNSS parser passes 49 synchronization tests and nine SSI tests.
The receiver version test uploads no firmware and uses no cellular data.
Runtime keeps the short SSI check at normal boot. The three GNSS supplies
are disabled after the test. No second SIT reader is started.

Partial camera and GNSS support can affect sleep power. Keep these
manual tests separate from the normal sleep baseline. The CSI test
restores its initial active domain state; that state still needs a
matched power measurement.

## Native front and main camera startup

Camera 24 and runtime 46 register front IMX355 and rear main IMX363 in one
media graph. Each native sensor driver controls reset, clock, and supplies.
Shared PMIC control permits one powered sensor at a time. Supplies turn
off between captures. The service saves both pin states and checks complete
hardware restoration on stop. The front rotation stays at 270 degrees.

The main sensor passes 20 RAW10 buffers, three processed RGB frames,
three GStreamer buffers, and Camera app JPEG capture and decode. The
combined graph passes repeated RGB capture and JPEG tests from both
sensors. Four switches in one Camera app session pass. CSI link and
native power owner match each active sensor. WirePlumber has no restart.

Four faults were corrected:

- Main clock-start errors were lost. The driver now returns the error
  and restores reset and supplies.
- The combined overlay added the CSI ports node twice. It now uses one
  fragment with two sensor endpoints.
- The startup helper forced CSI link 4. It now uses automatic link
  selection for front link 4 and main link 0.
- The front driver kept supplies on for one second after stream stop.
  An immediate main-camera start returned `EBUSY`. CSI now completes
  sensor runtime suspend before stream stop returns.

Source tests pass 144 supply order and failure cases, six main sensor
power cases, six CSI power handoff cases, and fifteen graph removal cases.
The exact RPM source compiles for ARM64 with `W=1`. Runtime startup tests
and the full local runtime RPM build pass.

COPR builds are camera
[11622598](https://copr.fedorainfracloud.org/coprs/build/11622598) and runtime
[11622599](https://copr.fedorainfracloud.org/coprs/build/11622599).
Host and phone signature checks pass. Both signed RPMs are installed.
Normal reboot starts both sensors automatically on kernel 20. The camera
service is enabled and active. Three app JPEG captures and decodes and
four further front/main switches pass on this boot. Sensor supplies turn
off after each test. WirePlumber has no restart. Package file verification,
kernel image verification, and protection checks pass. No system service
has failed. A fresh userdata build requires runtime 46.

Native wide-angle power, autofocus, image tuning, and camera sleep power
remain open. The Camera
app did not always select the sensor in its saved setting during tests.
Its switch button passes repeated selection tests. No proprietary firmware
or calibration data is included.

## Main-camera orientation

The user confirms main-camera live preview and requests a 90-degree
clockwise turn. Camera 25 sets rotation to 270 degrees in all three main
stream overlays. The front setting stays at 270 degrees. The native main
driver exposes the read-only rotation control. A local JPEG has EXIF
orientation 6 and decodes. The user confirms that the new main preview
is upright. The compiled graph checks both sensor rotation values.

COPR commit `8da4dc8` contains this change. Runtime 47 requires camera 25.
Signed camera build
[11622631](https://copr.fedorainfracloud.org/coprs/build/11622631) and runtime
build [11622654](https://copr.fedorainfracloud.org/coprs/build/11622654) pass.
Host and phone signature checks pass. Both RPMs are installed. Normal
reboot starts both sensors on kernel 20. Package file verification passes.
The service is enabled and active. No system service has failed.
The user confirms that both cameras work on the signed packages.

Signed camera 25 passes three app JPEG captures and decodes and four
front/main switches. A further main-camera JPEG after the runtime 47
reboot has EXIF orientation 6 and decodes. Sensor supplies turn off after
capture. WirePlumber has no restart. A fresh userdata build requires
runtime 47. Wide-angle native power, autofocus, image tuning, and camera
sleep power remain open. The saved app selection can still change during
startup discovery; switching after discovery passes.

## Native front-camera startup checkpoint

Camera 23, runtime 45, and private libcamera 0.7.2-5 provide normal
front-camera startup on signed kernel 20. The runtime RPM requires the
camera package. It enables `pixel6a-camera-setup.service`. The service
waits for protected CPU, battery, audio, and camera GPIO setup.

The native IMX355 driver controls reset, clock, AVDD, DVDD, and I/O power.
The graph stays registered. Supplies turn off between captures. No
capture timer is used. Checked service stop removes the graph and restores
saved supply, pin, controller, and CSI state. A failed detach keeps the
module loaded. Memory boundaries and hardware fault checks stay active.

Four faults were found and corrected:

- I/O power was off during I2C controller setup. Temporary I/O power now
  covers controller and sensor registration. That reference is released
  before capture.
- Libcamera cleared tracked requests while metadata was still pending.
  Release 4 cancels all tracked requests before it clears frame state.
- The stopped image processor kept queued work with old buffer references.
  Release 5 removes pending worker messages after stop and buffer return.
- Battery setup stops the charge timer during gauge initialization. A
  direct camera requirement on the timer canceled its pending start job.
  Runtime now requires battery setup and wants the timer. It still checks
  that all protection services are active before it loads any module.

Camera 23 and runtime 45 use the confirmed upright front-camera setting.
Both front stream overlays set sensor rotation to 270 degrees. The
native sensor exposes it as a read-only V4L2 control. The user confirms
that the front preview is upright with this setting. Host and phone
signature checks pass. Camera 23 and runtime 45 are installed. Normal
reboot starts the camera automatically with this setting. A PipeWire
stream sends `image-orientation=rotate-90`. A new JPEG has EXIF orientation
6. Photo capture and decode pass. WirePlumber has no restart. Sensor
supplies are off after the test.

The user confirms live preview, app reopen, photo capture, video capture,
and QR scanning. Camera 21 and runtime 43 passed ten local photo sessions
and ten further signed photo sessions with one WirePlumber process and
no restart. Those
signed tests ran after normal reboot. Supplies were off after every
session. Camera 23 changes only the front rotation metadata. The actual
supply code passes 39 order and failure cases. Seven detach cases, thirteen
CSI shutdown cases, and eight runtime startup cases pass. The exact camera
source compiles with `W=1` and passes its package checks. The runtime RPM
passes its full local build checks. All three signed sensor tests pass
20 full-size RAW buffers, three RGB frames, and three GStreamer frames
per sensor. Each test restores saved hardware state. Automatic front
startup is restored after the manual tests. GNSS startup and version
checks pass. WirePlumber still has no restart. Protection services stay
active and no system service has failed.

Signed COPR builds are libcamera
[11622323](https://copr.fedorainfracloud.org/coprs/build/11622323), camera
[11622414](https://copr.fedorainfracloud.org/coprs/build/11622414), and runtime
[11622415](https://copr.fedorainfracloud.org/coprs/build/11622415).
Host and phone signature checks pass. All three RPMs are installed.
Temporary library and systemd debug settings are removed. The camera
service is enabled and active. Normal reboot starts the camera without
a manual command. All protection services are active. No system service
has failed. A fresh userdata build requires runtime 45 and receives
the camera and library through its dependencies.

Stop automatic startup before a bounded manual test:

```sh
systemctl stop pixel6a-camera-setup.service
python3 /usr/libexec/pixel6a/camera-stream-test.py imx355 --automatic-front
systemctl start pixel6a-camera-setup.service
```

Native rear-camera power, autofocus, image tuning, and camera sleep power
remain open. This camera test gives no sleep-power result.

## Current image test

Checkpoint date: 27 December 2026. The normal `make clean`, `make build`,
and `make flash` commands passed. All three images were built again and
flashed to slot `a`. The build used no Make overrides. Image hash checks
passed. Boot and userdata contained the same kernel image.

The phone started from `PARTLABEL=userdata`. The 3 GiB filesystem grew to
108.5 GiB. Stock firmware extraction and SELinux relabeling completed.
SELinux remains permissive. Slot `a` was confirmed. System and user
service checks showed zero failures. All 29 expected image services were
enabled. All 15 checked modules matched the kernel ABI and module index.
The user confirmed Phosh, battery percentage, Settings, and Wi-Fi networks.

| Signed package | Version and release |
| --- | --- |
| `kernel-pixel6a` | `7.3.0-8.fc45` |
| `pixel6a-runtime` | `1.0-20.fc45` |
| `pixel6a-aoc` | `7.3.0-3.fc45` |
| `pixel6a-amplifiers` | `7.3.0-2.fc45` |
| `pixel6a-vibration` | `7.3.0-9.fc45` |
| `pixel6a-modem` | `7.3.0-10.fc45` |
| `pixel6a-rtc` | `7.3.0-2.fc45` |
| `pixel6a-gnss` | `7.3.0-5.fc45` |
| `pixel6a-boot-support` | `1.0-2.fc45` |
| `pixel6a-phosh-gdk` | `3.24.52-5.fc45` |
| `pixel6a-gstreamer-v4l2` | `1.28.10-3.fc45` |

Runtime `1.0-20` passed
[COPR build 11602438](https://copr.fedorainfracloud.org/coprs/build/11602438).
The current kernel ABI is `7.3.0-pixel6a.fc45.aarch64`.

## Power repair tests

On 27 December 2026, signed kernel `7.3.0-9`, modem `7.3.0-11`,
Wi-Fi `7.3.0-7`, and runtime `1.0-23` passed installation and RAM boot.
The running kernel matched the installed image. Modem registration,
Wi-Fi gateway traffic, display startup, and protection services passed.
The UFS device reset change alone did not fix resume.
The modem sleep handshake completed. The initial cycle returned with
no Wi-Fi trap or command timeout, but UFS and modem PCI power errors
remained. Later diagnostic UFS levels did not provide a reliable fix.
The active-link test caused storage access errors. A direct reboot
restored USB SSH and storage access from the saved boot image.

Kernel release 10 keeps the GS101 PHY state in Hibern8. It also makes
wake diagnostics available through dynamic debug. Wi-Fi release 8 adds
normal offline root-port access. Modem release 12 holds the PHY rails
before CP power-on and releases them after power-off. The earlier port
never used this rail hold. The signed COPR builds passed.

These four RPMs passed RAM boot, slot `a` flash, and normal startup.
System and user service checks showed zero failures. Modem registration,
protected audio, and Wi-Fi gateway traffic passed. One suspend cycle
reported zero modem PCI power errors. Offline root reads returned real
register values with the PHY rails held. The modem registered again after
wake. Link-down and completion-timeout counters stayed zero. Phosh kept
the same session. Wi-Fi returned without a firmware trap or command timeout.

The first wake interrupt was modem IRQ `190`. The cycle returned before
the requested long sleep. UFS still reported a Hibern8 exit failure.
Kernel release 11 moves PHY Hibern8 settings before clock stop, as stock
Android does. It also adds a missing PHY table end entry. The local C checks
pass. Signed COPR build
[11602861](https://copr.fedorainfracloud.org/coprs/build/11602861) passed.
The new boot image passed its header, AVB, and initramfs module checks.
The kernel 11 RAM test passed startup, but it still reported five UFS
power and link error lines during one suspend cycle. Modem IRQ `190`
caused early wake. The user confirmed that the screen woke before Power.
There were no modem PCI power errors, Wi-Fi traps, command timeouts, or
kernel faults in that cycle. Modem registration and gateway traffic passed
after wake. Phosh kept the same session. Keep automatic suspend disabled.
Do not use diagnostic UFS levels as a persistent workaround.

Display release 2 accepts a zero SysMMU control value only in disabled
identity mode with the expected hardware version. This preserves the
bootloader state without register writes. Warnings remain active for
translation clients and inaccessible hardware. Signed build
[11602906](https://copr.fedorainfracloud.org/coprs/build/11602906) passed its C checks.
The kernel 11 RAM test reported no SysMMU control errors at startup or wake.
Runtime `1.0-25` passed all 58 package tests in signed build
[11602897](https://copr.fedorainfracloud.org/coprs/build/11602897).

The normal `make -B boot` and `make -B userdata` targets rebuilt both
images with kernel `7.3.0-11`. Userdata also contains runtime `1.0-25`,
display `7.3.0-2`, modem `7.3.0-12`, and Wi-Fi `7.3.0-8`.
The kernel image and UFS module match between both roots. Initramfs contains
the matching UFS host and PHY modules. Boot is 64 MiB, userdata is 3 GiB,
and the unchanged vendor boot is 64 MiB. All files belong to the host user.
These new RPMs are installed on the phone. Its installed boot image remains
kernel release 10. The phone now runs kernel 11 from RAM. Its UFS sleep
fault remains open. No userdata flash was done.

Kernel 12 adds the GS101 reference-clock stop control and dynamic Hibern8
clock records. Modem 13 waits for both power workers and the PCI transition
lock before completing sleep. The one-second limit and late wake checks
remain active. Runtime 26 requires these two RPMs. All three signed COPR
builds passed. The kernel and modem tests compile the actual C callbacks.
Runtime passed all 58 package tests. The rebuilt kernel 12 boot image passed
its header, AVB, and initramfs module checks. It is 64 MiB and belongs to
the host user. Kernel 12, modem 13, and runtime 26 passed signed installation
on the phone. Kernel 12 passed RAM startup. The normal userdata build also
completed with these packages. The kernel image and UFS modules match
between the boot and userdata roots. These images have not been flashed.

The kernel 12 USB-connected test caught a late modem wake request and
refused sleep. The USB-free test entered sleep, then woke after about one
second from modem IRQ `190`. The user confirmed early screen wake in both
tests. Both tests reported five UFS power and link error lines. Neither
test reported modem PCI power errors, Wi-Fi traps, or kernel faults.
Modem registration and three small Wi-Fi gateway packets passed after
wake. The root filesystem and protection services remained available.

USB is not the cause of this fault. Dynamic debug showed normal UFS
clock-gating exits working before system sleep. The failure occurred
during storage resume after VCC was restored. Kernel 13 adds the GS101
VCC supply delay. Modem 14 checks pending host wake requests and reserved
messages before sleep. Local C checks and both signed COPR builds pass.
Both RPMs passed signed installation on the phone. Kernel 13 and modem 14
passed RAM startup. One system sleep cycle still reported five UFS power
and link error lines. Modem IRQ `190` caused early wake. The IRQ handler
read a real modem wake request. PCI power errors, Wi-Fi traps, and kernel
faults stayed at zero. The desktop, Wi-Fi, and registration recovered.

The stock GS101 driver sets system storage sleep to `UFS_PM_LVL_5`.
This uses full device power-off and link-off, then full initialization on
wake. The native driver had kept the core Hibern8 default. Kernel 14
selects the stock system mode in GS101 initialization. Runtime idle keeps
its current mode. All three C test groups passed in signed COPR build
`11603055`. The signed RPM passed installation. The normal `make -B boot`
build passed image checks. RAM startup passed. The phone reported system
mode 5 and runtime mode 3. One sleep cycle removed the fatal Hibern8 exit
errors. It still had one peer attribute error and three PHY calibration
error lines. Modem IRQ `190` caused early wake. Wi-Fi and registration
recovered.

Modem 15 gives the CP interface ownership of endpoint PCI power during
suspend-to-idle. Signed COPR build `11603062` passed its C test groups.
The signed RPM passed installation and RAM startup on kernel 14.
One separate sleep cycle still woke early from IRQ `190`. The handler
read a real modem wake request. PCI power errors stayed zero. The same
UFS errors remained. Wi-Fi and registration recovered.

Kernel 15 defers PHY power-on to full GS101 link initialization. It also
sets the connection idle before peer updates and returns PHY init errors.
Signed COPR build `11603119` passed all four C test groups. The RPM
signature passed on the host and phone. The kernel is installed. The
normal rootless boot image passed header, compression, and AVB checks.
Its UFS module matches the signed package. Keep automatic suspend disabled.

Modem 16 requires 30 ms of continuous idle after AP-active is lowered.
The modem 15 log showed a real wake request about 15 ms after the sleep
check completed. The new check keeps processing requests during this
interval. The one-second limit and noirq check remain. Signed COPR build
`11603130` passed all C test groups. RPM signature checks and installation
passed on the phone.

Kernel 15 and modem 16 passed RAM startup together. One sleep cycle had
zero UFS, PHY, PCI power, Wi-Fi, and kernel fault errors. Modem IRQ `190`
still caused early wake. Registration, Wi-Fi gateway traffic, and the
protection services passed after wake. The loaded CP interface module
matches the signed modem 16 RPM. Longer sleep and repeated wake tests
remain required.

The next test stopped ModemManager temporarily. The user reported early
screen wake. The recovered journal display appeared to show a 2929-second
preparation gap. Original kernel timestamps later disproved that gap.
The handshake completed before the long interval. This cycle also had
a Wi-Fi firmware trap. UFS, PHY, and PCI power errors stayed at zero.
Stopping ModemManager can also turn off the radio, so this test does not
isolate control-port traffic alone.

Kernel 16 balances PHY initialization after full link-off sleep. The PHY
can remain initialized with its power count at zero. The new link startup
code releases that initialization before a fresh init call. The C test
covers ten restarts and final cleanup. All four local C test groups pass.
Signed COPR build `11604633` passed all four groups. The RPM signature
passed on the host. The normal `make -B boot` target completed. The 64 MiB
image passed header, compression, and AVB checks. Its initramfs UFS module
matches the signed package. The image belongs to the host user. The RAM
startup and one sleep cycle passed the checks below. Userdata and the
installed boot slot were not changed during this test preparation.

Runtime 27 selects the existing SIT quick suspend mode. Full mode removes
and recreates the modem object. Quick mode keeps the control port open,
reduces notifications before sleep, and restores them after wake. Calls
and SMS remain outside that notification filter. All 58 local package
tests pass. Signed COPR build `11604678` passed the same 58 tests. The RPM
signature passed on the host. Signed installation and RAM startup passed.

Cycle 18 used kernel 16, modem 16, and runtime 27 with ModemManager
running. It recorded zero UFS, PHY, PCI power, Wi-Fi, or kernel fault
errors. Preparation and resume took about 3.64 seconds. Modem IRQ `190`
caused early wake about 2.76 seconds after the CP sleep handshake in
original kernel timestamps. The user confirmed early
screen wake. Three small Wi-Fi gateway packets and protection checks
passed after wake. The process-stack
observer caught a short Wi-Fi ioctl wait during the post-suspend notifier
chain. It did not prove a preparation stall.

The recovery timer rebooted the phone during log analysis. The phone
returned to its older installed boot image. Runtime correctly refused
some kernel-dependent services because root contains kernel 16. Stop
each recovery timer immediately after the first successful SSH, Wi-Fi,
and protection checks. Do this before detailed log collection.

Modem release 17 adds jiffies, boottime, and exit-reason records to the
existing quiet wait. It changes no sleep behavior. Local callback checks
and spec parsing pass. Signed COPR build `11606223` passed its package
checks. Signature verification and installation passed on the phone.
The records confirmed an eight-tick quiet wait: 32 ms by jiffies and
about 29 ms by boottime. The earlier short intervals used journal receipt
times. For kernel event timing, use the JSON
`_SOURCE_MONOTONIC_TIMESTAMP` field. The journal receipt field is
`__MONOTONIC_TIMESTAMP`. It can advance by minutes before queued kernel
records are received after sleep. This also explains the apparent
49-minute preparation stall.

Cycle 19 passed a longer suspend test on kernel 16, modem 17, and runtime
27. Preparation to the handshake took about 0.43 seconds. The Wi-Fi
suspend and resume callbacks were about seven minutes apart. The user
pressed Power and saw the desktop about six seconds later. Both SSH
paths, registration, Wi-Fi gateway traffic, and protection checks passed.
The boot ID stayed the same. UFS, PHY, PCI power, kernel fault, and kernel
warning counts were zero. Wi-Fi had one five-second command timeout and
one firmware trap. Its existing recovery restored the connection.
Fix Wi-Fi resume and repeat physical wake tests before enabling automatic
suspend. No userdata, vendor, or installed boot image was flashed.

Cycle 20 repeated the Power wake test. The Wi-Fi sleep and wake callbacks
were about 75 seconds apart. It again had one command timeout and firmware
trap. The user saw the desktop six to seven seconds after Power. UFS,
PHY, PCI power, kernel fault, and kernel warning counts were zero. Modem
registration, both SSH paths, gateway traffic, and protection passed.
The shorter test confirms that Wi-Fi resume still needs repair.

The persistence audit passed. Hardware startup services are enabled.
The installed kernel image matches the verified boot input. The loaded
modem and UFS module build notes match the signed packages. RPM
verification found only expected generated depmod index changes. No test
recovery timer remains. Runtime 28 requires kernel 16 and modem 17. The
builder now requires kernel 16 and runtime 28. This preserves the tested
package set in later builds.

Signed runtime 28 build `11606405` passed all 58 package tests. Signature
verification and installation passed on the phone. Hardware services
remain active. The tested kernel 16 boot image was installed in `boot_a`.
Its readback SHA-256 matches the tested image. Read-only access was
restored. The previous image is backed up on the host. Userdata and
vendor boot were unchanged.

Normal reboot passed. The installed boot image, root kernel image, and
loaded modem/UFS modules match the verified packages. Slot `a` is
confirmed. The user confirmed that the desktop is visible after normal
reboot. No startup jobs or failed system units remain. Modem, RTC,
GNSS, vibration, audio, CPU protection, and charging services are active.
USB SSH, Wi-Fi SSH, registration state 8, and three small Wi-Fi gateway
packets passed. No test recovery timer remains. The power checkpoint is
now persistent. The known Wi-Fi resume timeout and firmware trap still
need repair. Keep automatic suspend disabled. Existing local userdata
images must be rebuilt before a full `make flash` operation.

| Power fix | Signed COPR build |
| --- | --- |
| UFS PHY retention and wake diagnostics, kernel `7.3.0-10` | [11602804](https://copr.fedorainfracloud.org/coprs/build/11602804) |
| Offline modem PCI root access, Wi-Fi `7.3.0-8` | [11602805](https://copr.fedorainfracloud.org/coprs/build/11602805) |
| Modem PHY rail hold, modem `7.3.0-12` | [11602814](https://copr.fedorainfracloud.org/coprs/build/11602814) |
| UFS PHY clock order and table bounds, kernel `7.3.0-11` | [11602861](https://copr.fedorainfracloud.org/coprs/build/11602861) |
| SysMMU identity mode check, display `7.3.0-2` | [11602906](https://copr.fedorainfracloud.org/coprs/build/11602906) |
| Kernel dependency update, runtime `1.0-25` | [11602897](https://copr.fedorainfracloud.org/coprs/build/11602897) |
| GS101 reference-clock stop control, kernel `7.3.0-12` | [11602955](https://copr.fedorainfracloud.org/coprs/build/11602955) |
| Modem power work completion, modem `7.3.0-13` | [11602956](https://copr.fedorainfracloud.org/coprs/build/11602956) |
| Persistent dependency update, runtime `1.0-26` | [11602958](https://copr.fedorainfracloud.org/coprs/build/11602958) |
| GS101 VCC supply delay, kernel `7.3.0-13` | [11603019](https://copr.fedorainfracloud.org/coprs/build/11603019) |
| Pending host wake requests, modem `7.3.0-14` | [11603020](https://copr.fedorainfracloud.org/coprs/build/11603020) |
| Stock GS101 system storage sleep mode, kernel `7.3.0-14` | [11603055](https://copr.fedorainfracloud.org/coprs/build/11603055) |
| CP ownership of PCI power, modem `7.3.0-15` | [11603062](https://copr.fedorainfracloud.org/coprs/build/11603062) |
| Full GS101 PHY restart, kernel `7.3.0-15` | [11603119](https://copr.fedorainfracloud.org/coprs/build/11603119) |
| Stable modem sleep transition, modem `7.3.0-16` | [11603130](https://copr.fedorainfracloud.org/coprs/build/11603130) |
| Balanced GS101 PHY initialization, kernel `7.3.0-16` | [11604633](https://copr.fedorainfracloud.org/coprs/build/11604633) |
| Quick SIT modem sleep, runtime `1.0-27` | [11604678](https://copr.fedorainfracloud.org/coprs/build/11604678) |
| Modem sleep timing records, modem `7.3.0-17` | [11606223](https://copr.fedorainfracloud.org/coprs/build/11606223) |
| Tested power package requirements, runtime `1.0-28` | [11606405](https://copr.fedorainfracloud.org/coprs/build/11606405) |

## Wi-Fi cycle 21

Cycle 21 used installed kernel 16, modem 17, runtime 28, and Wi-Fi 8.
The extra ARP and filter sleep settings were temporarily disabled.
The normal firmware D3 request and endpoint D3hot transition still ran.
The screen stayed off until Power wake. About 80 seconds passed between
Wi-Fi D3 ACK and resume. The desktop returned in 6–7 seconds.

Host-ready was sent. The first restore command, `excess_pm_period`,
timed out. Firmware reported the same TRAP 4. This rules out the extra
ARP and filter settings as the sole cause. UFS, PHY, PCI power, and kernel
error counts stayed at zero. Wi-Fi recovered. USB and Wi-Fi SSH, three
small LAN gateway packets, and protection checks passed. The temporary
settings were restored. The recovery timer was stopped.

Wi-Fi release 9 adds an optional endpoint D0 test during s2idle. It is
disabled by default. Firmware sleep and host-ready remain active. Local
callback and patch checks pass. Signed COPR build
[11606589](https://copr.fedorainfracloud.org/coprs/build/11606589) passed.
The shared PCI module has the same build ID and symbol records as release 8.

The RPM signature and installation passed. The first reboot exposed an
old clock floor: the phone clock was earlier than the new RPM signature.
RPM rejected the package until the clock was corrected from the build host.
The corrected time was saved in the existing `/usr/lib/clock-epoch` file.
A second normal boot passed automatic Wi-Fi, modem, audio, and protection
startup. There were no failed system units. Modem registration and three
small LAN gateway packets passed. The loaded Wi-Fi module matches the signed
RPM. Device validation of the optional D0 mode remains required.

## Wi-Fi cycle 22

Cycle 22 used kernel 16, modem 17, runtime 28, and Wi-Fi 9.
The optional D0 mode was enabled for this test. Firmware D3 ACK,
endpoint D0 retention, and host-ready wake all ran.

The modem wake GPIO caused IRQ `190` about 1.3 seconds after sleep began.
The user confirmed that the screen woke before Power was pressed.
Wi-Fi resumed without a command timeout or firmware trap. UFS, PHY,
PCI power, and kernel error counts stayed at zero.

This short sleep does not validate D0 mode for a 60-second interval.
USB and Wi-Fi SSH, three small LAN gateway packets, and protection
checks passed. The normal mode and original log level were restored.
No recovery timer remains active. Automatic suspend remains disabled.

## Wi-Fi cycle 23

Cycle 23 repeated D0 mode with kernel 16, modem 17, runtime 28, and
Wi-Fi 9. The normal firmware sleep settings remained active.
About 157 seconds passed between Wi-Fi D3 ACK and resume.
The screen stayed off until Power. The desktop returned in 2–3 seconds.

Host-ready was sent. All firmware restore commands completed.
Wi-Fi command timeout and firmware trap counts stayed at zero.
UFS, PHY, PCI power, kernel fault, and warning counts stayed at zero.
The modem completed its sleep handshake without an early wake.

USB and Wi-Fi SSH, three small LAN gateway packets, and protection
checks passed. The boot ID did not change. The recovery timer was stopped.
The normal mode and original log level were restored.
This is the first long D0 cycle to pass. Repeat long cycles before making
this mode persistent. Automatic suspend remains disabled.

## Wi-Fi cycles 24 and 25

Both repeats used the same D0 mode. Modem IRQ `190` ended sleep early.
Cycle 24 slept for about four seconds. Cycle 25 slept for about ten
seconds. The user observed a short black screen in both tests.

Wi-Fi resumed without a command timeout or firmware trap in both cycles.
UFS, PHY, PCI power, kernel fault, and warning counts stayed at zero.
USB and Wi-Fi checks passed. The recovery timers were stopped.
The normal mode and original log level were restored.

These short cycles do not complete the long sleep checks. Identify the
modem wake message through the existing SIT reader before further repeats.
Keep automatic suspend disabled. Do not suppress the modem wake IRQ.

The optional receive metadata trace is available in signed modem tools
`1.25.95-2`. COPR build
[11606760](https://copr.fedorainfracloud.org/coprs/build/11606760) passed
all 21 upstream tests and the actual metadata helper checks. The trace
records time since boot, message type, message ID, and transaction token.
It is disabled by default. It uses the existing SIT reader and does not
record payloads or subscriber data.

The signed upgrade and normal reboot passed. Modem registration,
USB and Wi-Fi SSH, gateway traffic, and protection services passed.
A temporary service setting enables the trace for the next watched test.
D0 mode remains disabled. No persistent D0 setting was added.

## Traced cycle 26

The modem acknowledged indication filter `0x0928` and screen state
`0x0902` before ModemManager released the sleep inhibitor.
Modem IRQ `190` ended sleep about 4.6 seconds after Wi-Fi D3 ACK.
No SIT indication or late response was recorded before resume.
The first received responses belonged to the normal resume queries.
This does not identify events on the other modem channels.

Wi-Fi, UFS, PHY, PCI power, and kernel error counts stayed at zero.
The CPU guard then hit its five-second watchdog after tasks restarted.
Its fallback applied minimum CPU limits, and the guard restarted.
This userspace fault occurred after the modem wake.

An existing kernel debug site can record channel names and queue counts.
Use this site for the next test. Do not add another SIT reader.

## CPU sleep unit test, cycle 27

The temporary unit stopped the CPU guard before sleep. This also stopped
the modem services that require the guard. The screen woke early.
This test cannot identify the modem wake cause in the normal service state.
The unit was removed. Its RPM source changes were removed before publication.

A normal reboot restored the CPU guard and all modem services.
Wi-Fi association, three small LAN gateway packets, modem registration,
and protection checks passed. No system units failed.

Systemd pauses the service watchdog when it freezes the service cgroup.
It resets the watchdog when it thaws the cgroup. A seven-second awake
freeze and thaw kept the CPU guard and modem services active. The CPU
guard PID did not change. Its restart count stayed at zero.
CPU frequency limits stayed in place. Kernel thermal control stayed active.
Test this method during sleep before adding it to the runtime RPM.

## Traced cycle 28

The revised CPU sleep unit used systemd `freeze` and `thaw`.
The CPU guard kept the same PID and had no watchdog restart.
All modem services stayed active. The temporary unit stopped correctly
after wake and left the guard in the running state.

The modem wake GPIO ended sleep about 2.4 seconds after Wi-Fi D3 ACK.
The first received channel after wake was `oem_ipc1`, which carries GEMS.
The next received channel was SIT. Its responses belonged to resume
queries. Both SIT sleep commands were acknowledged before sleep.
No SIT indication was recorded before wake.

The first GEMS receive is a lead. Its header type is still unknown.
It does not prove that GEMS caused the wake. An optional header trace
is prepared in the modem daemon RPM. It uses the existing handler and
records no payload. Identify the header before changing modem sleep policy.

Wi-Fi command timeout and firmware trap counts stayed at zero.
UFS, PHY, PCI power, kernel fault, and warning counts stayed at zero.
USB and Wi-Fi SSH, three small gateway packets, modem registration,
and protection checks passed. The recovery timer was stopped.
Normal Wi-Fi mode and original log settings were restored.
Automatic suspend remains disabled. The CPU unit is still temporary.

## GEMS temperature requests, cycle 29

The first GEMS message after wake was a temperature request, ID `0x0a`.
It arrived about ten seconds after the preceding temperature request.
The existing handler did not respond to these requests.
The protocol defines an empty temperature response with the same token.
This is a confirmed handler defect. Its role in early wake still needs
a device test with the response fix.

The screen woke early. The kernel sleep interval was about 5.6 seconds.
The CPU guard kept the same PID and had no watchdog restart.
All modem services stayed active. Wi-Fi, UFS, PHY, PCI power, and kernel
error counts stayed at zero. Normal Wi-Fi mode was restored.

The runtime RPM now contains the CPU freeze unit and its sleep dependency.
It requires modem daemon `0.1.0-3`, which adds the temperature response.
New userdata builds require runtime `1.0-29`.
Signed modem daemon `0.1.0-3` passed all 44 package tests.
Signed runtime `1.0-29` passed its package checks. Both were installed,
and package verification passed. Normal reboot restored all services.
The CPU sleep dependency came from the RPM without a temporary copy.
USB and Wi-Fi SSH, modem registration, and protection checks passed.
Keep automatic suspend disabled until long sleep tests pass repeatedly.

## Long sleep with packaged fixes, cycle 30

Cycle 30 used kernel 16, modem 17, runtime 29, Wi-Fi 9, and modem daemon 3.
The optional Wi-Fi D0 mode was enabled only for the test.
The kernel sleep interval was 85.5 seconds. The desktop returned in
2.6 seconds after the Power instruction. No early modem wake was recorded.

The CPU guard kept its PID and had no watchdog restart. Its RPM unit
froze the guard before sleep and thawed it after wake. All modem services
stayed active. The GEMS temperature request arrived 4.4 seconds after
sleep exit. Both SIT sleep commands were acknowledged before sleep.
No GEMS or SIT packet was recorded during sleep.

Wi-Fi command timeout and firmware trap counts stayed at zero.
UFS, PHY, PCI power, kernel fault, and warning counts stayed at zero.
USB and Wi-Fi SSH, three small gateway packets, modem registration,
and protection checks passed. The boot ID did not change.
The recovery timer was stopped. Normal Wi-Fi mode and the original
log settings were restored.

This is the first long sleep pass with the packaged GEMS response fix
and CPU sleep unit. Repeat two long cycles before making Wi-Fi D0 mode
persistent. Automatic suspend remains disabled.

## Repeated long Wi-Fi sleep checks, cycles 31 and 32

The next two watched cycles used the same installed kernel 16, modem 17,
runtime 29, Wi-Fi 9, and modem daemon 3. D0 mode was enabled for the tests.
The kernel entry-to-exit intervals were 301.2 and 307.7 seconds. The screen
stayed off until Power. The desktop returned. Both SSH paths, association,
modem registration, three small LAN gateway packets, and protection
checks passed after each wake.

Together with cycle 30, these are three long passes. Wi-Fi firmware traps,
command timeouts, UFS, PHY, PCI power, and kernel error counts were zero.
No early modem wake occurred. The CPU guard kept its process and had no
restart. The RPM sleep unit froze and thawed it on all three cycles.
Temporary tracing was removed and recovery timers were stopped.

Runtime 1.0-30 selects the tested D0 setting in its existing Wi-Fi startup
script. It requires Wi-Fi 7.3.0-9 or later. New userdata builds require
runtime 1.0-30. The GEMS response and CPU sleep fixes remain RPM-owned.
No new service or kernel build is needed. Wi-Fi client operation and
repeated resume pass. Sleep power use is unmeasured. Automatic suspend
remains disabled.

Signed [COPR build 11607007](https://copr.fedorainfracloud.org/coprs/build/11607007)
passed all 58 runtime package tests. Host and phone signature checks and
installation passed. A normal reboot loaded runtime 1.0-30 and selected
D0 `Y` without a manual write. RPM verification passed. Both SSH paths,
Wi-Fi association, small LAN gateway tests, modem registration, Phosh,
and protection services passed. The CPU guard had no restart. No startup
job or failed system service remained. The RPM CPU sleep dependency was
present. The test tracing files were removed before reboot.

## Unplugged Wi-Fi power check

The 29 December 2026 test uses kernel 16, modem 17, Wi-Fi 9, and runtime 33.
USB online is zero. Wi-Fi power save is on. Runtime keeps the tested D0
setting. The installed systemd configuration selects `freeze`.

The test records gauge charge counter, voltage, current, capacity, and
temperature before and after a watched sleep cycle. The gauge exports
charge counter in microampere-hours and voltage in microvolts. Whole-cycle
average current in milliamperes is charge used times 3.6 divided by elapsed
seconds. Average power in milliwatts is that current times average volts.
The estimate includes preparation and resume. Counter resolution and the
single cycle limit its precision. No SSH traffic is sent during sleep.

The first two helpers started `suspend.target` directly. This bypassed
logind and its ModemManager sleep notice. Their short cycles do not
qualify normal suspend. The corrected helper requests sleep through
logind and waits for both `PrepareForSleep` notices.

The corrected whole cycle lasted 708.565 seconds. The kernel sleep interval
was 707.914 seconds. The user confirmed that the screen woke before Power.
The modem wake GPIO became active at the end of the interval. Wi-Fi resumed
its retained D0 state without a timeout. No system service failed. The CPU
guard had no restart. The boot ID stayed unchanged.

Gauge charge use was 48000 microampere-hours. The coarse whole-device
estimate is 244 mA and 1.02 W. USB stayed disconnected. This estimate is
not Wi-Fi-only power. It needs repeat measurements. Monotonic time kept
advancing during this kernel's sleep cycle.

Kernel 16 has CPU idle and idle tick suppression disabled. The phone has
no CPU idle driver, although its Device Tree has idle-state nodes. The
kernel package also checks that CPU idle is disabled. CPU idle and timer
changes therefore need a separate kernel test. Keep the tested Wi-Fi D0
setting and automatic suspend disabled. Identify the later modem wake
message before changing notification policy.

A second USB-free cycle lasted 1401.790 seconds. The user confirmed that
the screen stayed off until Power. Both logind notices passed. Wi-Fi
restored D0 without a timeout. The CPU guard had no restart. The boot ID
stayed unchanged, and no system service failed. Charge use was 100000
microampere-hours. The coarse whole-cycle estimate was 257 mA and 1.06 W.
Temporary tracing recorded SIT responses after resume. It recorded no
SIT receive header during the sleep interval. This does not explain the
earlier unrequested wake. Temporary modem tracing and recovery were removed.

A 605.212-second test passed Bluetooth discovery, ten Wi-Fi scans, thirty
LAN echo replies, and sixty Bluetooth state checks. Wi-Fi stayed connected
at 5200 MHz. Discovery stopped correctly. The CPU guard had no restart,
and no system service failed. This checks discovery with 5 GHz Wi-Fi.
Headset traffic, 2.4 GHz Wi-Fi, and access point mode remain untested.

## Idle tick suppression trial

The local kernel enables `CONFIG_NO_HZ_IDLE=y` and keeps CPU idle disabled.
Kernel and module compilation, four UFS test groups, and RAM boot pass.
Thirty-five checked public layout values match kernel 16. No old export
is removed or changed. Phosh, modem registration, Wi-Fi scans, small LAN
transfers, Bluetooth discovery, and protection startup pass.

The USB-free whole cycle lasted 2667.245 seconds. It completed the requested
five minutes, then woke before the user's later Power press. The kernel
recorded modem wake IRQ 190 before the modem GPIO handler and resume.
The modem sleep handshake took 32 ms. Wi-Fi restored D0 without a timeout.
The boot ID stayed unchanged. The CPU guard had no restart.

Gauge charge use was 160000 microampere-hours. The coarse whole-cycle
estimate was 216 mA and 0.88 W. This is lower than the earlier 244 and
257 mA samples. Different durations and temperatures limit the comparison.
It does not qualify low-power operation. The eight ARM timer IRQ changes
were 580, 434, 459, 663, 9149, 7268, 10016, and 3154. CPU idle and the modem
wake message remain open. Keep automatic suspend disabled.

Two temporary test services failed during resume. Their recovery timer had
expired during sleep. Reboot was refused while suspend was still active.
The helper then failed to stop the expired timer. Both sleep notices and
gauge measurements had already been saved. The two test failures and
wake diagnostics were cleared. No system service failed afterward.
Future watched tests must not use this automatic reboot timer.

Kernel release 17 contains the tested tick configuration. COPR build
[11609814](https://copr.fedorainfracloud.org/coprs/build/11609814) passed on
29 December 2026.
Do not increase the builder's minimum version before the RPM is published.

## PSCI CPU idle trial

On 29 December 2026, a separate RAM kernel enabled `CONFIG_CPU_IDLE=y`
and `CONFIG_ARM_PSCI_CPUIDLE=y`. Hierarchical idle domains stayed disabled.
The Device Tree, CPU limits, Wi-Fi D0 setting, and UFS settings were unchanged.
Both SSH paths, Phosh startup, modem registration, Wi-Fi scans, small LAN
transfers, Bluetooth discovery, and protection services passed. All eight
CPUs entered their idle state during the awake check.

The USB-free cycle lasted 1631.575 seconds. The first recorded wake was
IRQ 133, `KEY_POWER`. The user confirmed the visible desktop after Power.
Both logind notices passed. Wi-Fi restored D0 without a timeout. The boot
ID stayed unchanged. No system service failed. The CPU guard had no restart.
SIT headers appeared before sleep preparation and after resume. No receive
header was recorded between the sleep handshake and resume.

This trial does not pass the power check. Charge use was 158000
microampere-hours. The coarse whole-cycle estimate was 349 mA and 1.39 W.
Each CPU recorded about 35 to 41 million suspend idle entries. The ARM
timer interrupt changes were about 7.7 to 14.3 million per CPU. These
counts show many short entries. They do not establish their cause.
The user clock difference was 424.015 seconds. Do not treat this value as
the full sleep time or use it to calculate CPU load.

Keep the PSCI trial out of the RPM. Read the PSCI return values and timer
control state in a separate diagnostic RAM test. The first collector
looked for `s2idle_usage` and `s2idle_time` directly under `state1`.
This kernel supplies `state1/s2idle/usage` and `state1/s2idle/time`.
Use those paths for the next before and after samples. Temporary wake
tracing and SIT header tracing were removed after collection. The modem
file service was not restarted. No partition was flashed.

### Diagnostic v2 result

The next USB-free RAM test lasted 1269.867 seconds. The planned interval
was two minutes. The actual interval was longer because Power was pressed
later. IRQ 133, `KEY_POWER`, was the first recorded wake. The user reported
that the desktop returned in one second. Both logind notices passed.
Wi-Fi D0 resume passed. The modem remained registered. No checked kernel,
Wi-Fi, modem PCIe, UFS, or PHY error occurred. No system service failed.
The CPU guard had no restart.

The corrected before and after samples recorded 200101794 PSCI sleep
attempts. Every attempt returned locally from firmware with result `0`.
CPU context was not lost. The ARM64 `cpu_suspend()` code maps this return
path to `-EOPNOTSUPP` (`-95`). The CPU PM notifiers reported no failure.
The idle core ignored the failed entry and immediately tried again.

The ARM timer interrupt count increased by 78447530. The diagnostic timer
handler recorded real expirations. It recorded no `IRQ_NONE` result. The
first failed sleep sample had the physical timer disabled and a future
compare value. Thus, a timer expiration does not explain that first failure.
The firmware cause remains open. Do not describe firmware result `0` as a
rejected PSCI parameter.

Charge use was 110000 microampere-hours. The coarse whole-cycle estimate
was 312 mA and 1.19 W. This is not a controlled comparison with the tick-only
test. The clock difference was 310.202 seconds. The diagnostic full-freeze
counter measured 247.805 seconds. These measurements have different
accounting boundaries. Do not use either value as CPU busy time.

A separate RAM candidate waits with WFI after a failed GS101 sleep entry.
It preserves IRQ handling, CPU PM balance, and normal idle entry. It counts
the failed sleep state as rejected. It does not count WFI as successful
PSCI sleep. The kernel and modules compile. Boot image checks pass. The
35 checked public layout values and all existing export records match
kernel 16. RAM boot and a watched sleep test remain required. This candidate
is not in COPR or the installed boot partition. CPU idle stays disabled in
the persistent kernel.

### WFI RAM result

The WFI candidate passed RAM startup. Both SSH paths, all eight normal CPU
idle states, modem registration, Wi-Fi scanning, small LAN transfers,
Bluetooth discovery, and protection services passed.

The USB-free sleep cycle lasted 516.790 seconds. The planned interval was
two minutes. The user pressed Power later. The screen stayed off until
Power and returned in 1–2 seconds. IRQ 133, `KEY_POWER`, was the first
recorded wake. Both logind notices passed. The boot ID stayed unchanged.

There were 17 failed PSCI sleep attempts and 17 WFI waits across all eight
CPUs. The earlier diagnostic cycle had 200101794 attempts. The timer IRQ
count increased by 1574 over the full cycle, or about 3.05 per second. Only
two timer handler calls occurred in the sleep phase. The core recorded
failed sleep entries as rejected and did not count WFI as successful PSCI
sleep. The retry loop stopped in this test.

The full-freeze and full-unfreeze counts both increased by seven. The
hardware counter measured 514.732 seconds inside full-freeze intervals.
`CLOCK_MONOTONIC` advanced by 2.058 seconds over the full cycle.
Charge use was 32000 microampere-hours. The coarse whole-cycle estimate
was 223 mA and 0.86 W. This is not a controlled power comparison.

No checked kernel, Wi-Fi, modem PCIe, UFS, or PHY error occurred. The modem
remained registered. Wi-Fi scanning, small LAN transfers, and Bluetooth
discovery passed after resume. No checked service failed. The CPU guard
had no restart. Temporary wake logging was disabled after collection.

Deep PSCI sleep remains unresolved. Firmware still returned locally without
CPU context loss. WFI prevented the repeated failed entry. A signed kernel
boot and modem wake review remain required before persistence. A clean
two-file source patch is prepared without diagnostic counters. Its patch
application and style checks pass. COPR source and boot partitions are
unchanged.

### Second WFI cycle and modem wake

The next USB-free cycle lasted 1959.717 seconds, or 32 minutes 40 seconds.
It exceeded the planned five-minute interval. The user reported that the
screen woke before Power. The first recorded wake was modem IRQ 190.
The CP-to-AP wake GPIO read `1`. Wi-Fi resumed its retained D0 endpoint.
Both logind notices passed. The boot ID stayed unchanged.

There were 16 failed PSCI sleep attempts and 16 WFI waits across all eight
CPUs. The retry loop stayed stopped. The timer IRQ count increased by 747,
or about 0.38 per second over the full cycle. No timer handler call occurred
in the sleep phase. Full-freeze and full-unfreeze counts both increased by
eight. The hardware counter measured 1958.216 seconds in full-freeze
intervals. `CLOCK_MONOTONIC` advanced by 1.501 seconds.

The coarse whole-cycle estimate was 231 mA and 0.88 W. This is not a
controlled power comparison. Kernel, Wi-Fi, modem PCIe, UFS, and PHY error
checks were zero. Services, modem registration, Wi-Fi scans, small LAN
transfers, and Bluetooth discovery passed after resume. The CPU guard had
no restart. Temporary wake logging was disabled after collection.

The retained log has no SIT receive header for this wake. The modem message
remains unidentified. Calls, SMS, SIM changes, and network time remain
available as wake events under the current filter. Do not change this
filter from the GPIO result alone. The next test will record header IDs
through the existing SIT reader and channel names through the existing
kernel receive path. It will use no second reader or modem reset. Deep
PSCI sleep and signed kernel boot remain open. No partition was flashed.

The clean kernel passed RAM boot and startup checks on all eight CPUs.
Its image hash matches the prepared kernel. Diagnostic counters are absent.
Both SSH paths work, and no system service failed. Wi-Fi scanning, small LAN transfers, Bluetooth discovery, and modem
registration pass. The clean-kernel sleep result is recorded below.
COPR source and boot partitions are unchanged.

### Clean WFI kernel, 30 December 2026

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

## Supported functions

The checkpoint checked automatic startup and the four visible functions.
Earlier physical tests cover audio, calls, SMS, vibration, Bluetooth, and
Wi-Fi transfers. The table records both sets of results. The readiness
applies to the listed function. Other functions remain open.

| Function | Tested support | Remaining work |
| --- | --- | --- |
| Boot, storage, and USB | Rootless image build, userdata boot, USB SSH, filesystem growth, relabeling, and slot confirmation pass. | Continue regression checks after kernel changes. |
| Display, touch, and Settings | Native display and desktop pass. Earlier touch, brightness, and screen wake tests pass. The new image shows Settings. | Repeat display wake during suspend tests. |
| Wi-Fi | Startup, association, routing, and transfers pass. Release 9 D0 mode passed three long sleep cycles: 85.5, 301.2, and 307.7 seconds. No command timeout or firmware trap occurred. Runtime 30 selects the tested setting. The clean WFI RAM kernel also passed a 45.5-minute USB-free cycle with Power wake and desktop return in 1–2 seconds. | Signed kernel 18 passes two normal boots. Test sleep with the signed image. Reduce sleep power use. Test other Wi-Fi modes and headset traffic. |
| Battery and charging | Gauge startup and percentage reporting pass. Runtime 33 checks presence, health, voltage, capacity, and temperature on every timer run. Invalid readings select inhibit. | Test unplugged use, the 80% stop and 78% restart thresholds, and temperature limits. |
| NFC | Controller startup, target detection, and two read-only ISO-DEP data tests pass. Thirty standalone polling cycles also pass. Twenty cycles kept the controller powered. | Repeat physical tag removal and reading. The earlier timeout with neard active remains unexplained. NDEF and card emulation are untested. |
| RTC | Checked time and alarm writes pass. Signed RTC 4 and runtime 36 pass normal reboot. Nine awake alarms produce IRQ 128 and RTC events. | Test wake from sleep and backup retention. Startup does not set an alarm time. |
| GPU and CPU | Display and GPU startup pass. Earlier GPU shader checks pass at a fixed clock. CPU protection runs. The RPM sleep unit passed three long cycles with no watchdog restart. | Add and test dynamic clocks and power transitions. Keep the tested protection limits. |
| GNSS | GPIO, MCU wake, and an empty SSI header test pass. Release 6 checks both receive header lengths. The boot check restores state and removes its modules. | Implement firmware startup, payload reception, the Linux GNSS interface, gpsd support, and a satellite fix. |
| Camera | GPIO startup and PMIC restoration pass. Kernel 16 clock checks still show 24.576 MHz on all four CIS outputs. No checked parent gives exact 24 or 26 MHz. | Correct sensor clocks. Add supplies, sensor identification, CSI, ISP, and capture. |
| Modem, calls, and SMS | Earlier LTE data, SMS sending and reception, and call speech in both directions pass. Earpiece and speaker volume follow the slider. Startup and registration pass on the new image. | Check IMS/VoLTE, 2G data, and long-term operation. The image has no carrier-specific APN profile. |
| Audio | Speaker playback, volume keys, browser microphone input, and native call audio pass. Protection is active. All 69 AOC services are present. | Test Bluetooth call routing and headset microphone input. |
| Vibration and ringtone | The user confirmed ringtone and a 100 ms incoming-call vibration. Firmware extraction, motor startup, and feedback integration pass. | Test full vibration gain and suspend. The tested gain limit is ten percent. |
| Bluetooth | Earlier mouse input and headset media audio pass. Controller startup and two-minute discovery pass. Wi-Fi remains connected. | Test headset microphone input, call routing, keyboard input, and coexistence with Wi-Fi. |
| Video decoder | Signed MFC 3 and GStreamer 4 pass normal reboot. All four codecs pass 900 Full HD frames each, stopped and truncated streams, and full-stream recovery. H.264 and HEVC resolution changes pass. Ten-bit HEVC and VP9 pass native P010 pixel checks. | Test desktop playback, more profiles and damaged streams, and decoder state across sleep. |

## Fix order

Use this order for the remaining work. **Fix** means a known fault.
**Implement** means a missing function. **Validate** means that testing
has not yet confirmed the function. Validation can find further faults.

| Order | Area | Work type | Next step |
| --- | --- | --- | --- |
| 1 | System sleep power use | Measure | Three long Wi-Fi D0 cycles passed with the packaged GEMS response and CPU sleep fixes. No early modem wake, Wi-Fi fault, storage fault, or watchdog restart occurred. Runtime 30 selects this setting. Measure sleep power use before enabling automatic suspend. |
| 2 | Battery and charging | Validate | Check unplugged use, 80% charge stop, 78% charge restart, and temperature limits. |
| 3 | NFC tag reading | Validate | Thirty standalone polls pass. Repeat tag removal and read-only data reading without a controller reset. Check daemon ownership if the earlier timeout returns. |
| 4 | RTC alarms and retention | Implement and validate | Time setting and boot time policy pass. Signed alarm IRQ tests pass. Test wake from sleep and backup retention. |
| 5 | GPU and CPU power control | Implement and validate | Add dynamic clocks and test power transitions with the protection limits active. |
| 6 | GNSS | Implement | Start firmware, receive payloads, add the Linux GNSS interface and gpsd support, then obtain a satellite fix. |
| 7 | Camera | Implement | Select correct sensor clocks. Add supplies and identification, then CSI, ISP, and capture. |
| 8 | Modem carrier functions | Validate | Check IMS/VoLTE, 2G data, and long-term operation. Add support where these tests find a gap. |
| 9 | Remaining physical tests | Validate | Check Bluetooth headset microphone and calls, keyboard input, full vibration gain, and long desktop video playback. |

Power transitions also need display, Bluetooth, audio, vibration, and
modem checks. Keep automatic suspend disabled until sleep power use and
the remaining power transitions are tested. Use small cellular tests. Do not run speed tests on the limited SIM.
Basic call speech, call volume, ringtone, vibration, and SMS are already
tested. Their regression checks continue during the later stages.

## Earlier image test

Test date: 26 December 2026. The phone was first restored to stock Android.
Then `make build` built all three images without host root access.
`make flash` wrote userdata, vendor boot, and boot to slot `a`.
The local image SHA-256 checks passed before flashing. A final normal
reboot passed. Slot `a` stayed confirmed. No system or user services failed.
All manual modules stayed unloaded. No test recovery timer remained.

| Signed package | Version and release | COPR build |
| --- | --- | --- |
| `kernel-pixel6a` | `7.3.0-1.fc45` | Existing stable kernel |
| `pixel6a-boot-support` | `1.0-2.fc45` | [11598550](https://copr.fedorainfracloud.org/coprs/build/11598550) |
| `pixel6a-runtime` | `1.0-3.fc45` | [11598554](https://copr.fedorainfracloud.org/coprs/build/11598554) |
| `pixel6a-phosh-gdk` | `3.24.52-5.fc45` | [11598551](https://copr.fedorainfracloud.org/coprs/build/11598551) |
| `pixel6a-gstreamer-v4l2` | `1.28.10-3.fc45` | [11598553](https://copr.fedorainfracloud.org/coprs/build/11598553) |

The kernel ABI is `7.3.0-pixel6a.fc45.aarch64`.
GTK is `3.24.52-7.fc45`. GStreamer plugins-good is `1.28.10-2.fc45`.
The private library requirements select these tested versions.

The [GitHub image build](https://github.com/BOPOHA/pixel6a-builder/actions/runs/52013805906)
also passed. It built all three images. Its second job checked the
uploaded ZIP digest and each image SHA-256. The phone test used the local
images, which contain the user's local SSH access settings.
No SSH public key was committed.

| Function | Current remote check | Physical test or limit |
| --- | --- | --- |
| Boot and storage | Fedora starts from `PARTLABEL=userdata`. The 3 GiB filesystem grows to 109 GiB. USB SSH works. Slot `a` is confirmed. | First boot takes time for firmware extraction, relabeling, and hardware startup. |
| Firmware | Extraction from retained `super` completed. Later startup skips extraction through the completion stamp. | No proprietary firmware is included in Git, COPR, or the build inputs. |
| Desktop | Greetd and Phosh run. Phosh maps the private GDK library. No system or user services failed. | Repeat physical screen and touch checks on this image. |
| Display and GPU | Native startup passed. Three shader and pixel checks passed at 151 MHz. Brightness reads 600 of 2047. | Earlier physical brightness and screen wake tests passed. Dynamic clocks and full suspend remain open. |
| Battery and charge | Battery reports 94%. Temperature is valid. The 80% policy reports `inhibit-charge`. | Earlier battery percentage checks passed. Test unplugged use and both charge thresholds. |
| CPU | Thermal startup and the CPU guard run. | Full stock limits and real hot-trip tests remain open. |
| Wi-Fi | Startup passed. A scan found 13 networks. | Earlier connection and routing tests reached 440 Mbps download and 230 Mbps upload. Repeat connection after this clean install. |
| Bluetooth | Startup passed. The controller is powered. | Earlier mouse input passed. On 27 December 2026, the user confirmed headset audio. Headset microphone input and coexistence tests remain open. |
| Audio | Both factory calibration checks passed. Speaker controls are 1000, gain 17, and digital volume 817. PipeWire starts muted. | Earlier speaker playback and volume key tests passed. On 27 December 2026, the user confirmed Bluetooth headset audio and browser microphone input through YouTube voice search. Bluetooth headset microphone input remains untested. |
| Video decoder | Signed MFC 3 and GStreamer 4 pass normal reboot. All four codecs pass 900 Full HD frames each, stopped and truncated streams, and full-stream recovery. H.264 and HEVC resolution changes pass. Ten-bit HEVC and VP9 pass native P010 pixel checks. | Test desktop playback, more profiles and damaged streams, and decoder state across sleep. |
| NFC | Controller startup, initialization, and target detection passed. Six standalone scans passed after recovery. Two read-only ISO-DEP tests each read a 40-byte card directory response with status `9000`. | The earlier stalled state needs a confirmed cause. Repeat after tag removal. NDEF reading, payments, and card emulation remain untested. |
| Settings | The desktop package remains installed. | Earlier Settings tests passed. Repeat the remaining panels. |

## Earlier driver preparation tests

Five signed test RPMs were first installed separately on the phone.
Runtime release 4 requires GNSS for its bounded startup check. Release 5
also requires RTC for the read-only class interface. The other three
packages remain manual. Each stage used a separate
180-second recovery timer.
SSH, Phosh, and the protection services passed after each completed stage.
All manual test modules were unloaded after the tests.
The user then requested another camera module load. Both camera test
modules loaded again. The PMIC outputs returned to off. Phosh and the
protection services stayed active. This did not enable camera capture.

| Package | Version and release | Device result | Remaining function |
| --- | --- | --- | --- |
| `pixel6a-rtc` | `7.3.0-2.fc45` | Snapshots, read latch, and two manual class tests pass on kernel release 5. Runtime release 5 starts the read-only class after normal reboot. Sysfs and ioctls agree. Phone health checks pass. | Boot time policy, time setting, alarms, and backup power. |
| `pixel6a-camera` | `7.3.0-3.fc45` | The stock PMIC sequence and restoration pass. CIS_CLK0 through CIS_CLK3 report 24.576 MHz. The eight current parent rates cannot give exact 24 MHz, 19.2 MHz, or 26 MHz with the checked divider. Phone health checks pass. | Correct sensor clocks, supplies, sensor identification, CSI, ISP, and capture. |
| `pixel6a-vibration` | `7.3.0-8.fc45` | Manual vibration passed. The user felt the repeated 100 ms pulse. Firmware 7.2.81, force feedback, IRQ cleanup, GPIO restoration, and phone protection checks passed. | Normal startup, desktop feedback, full output gain, and suspend. |
| `pixel6a-gnss` | `7.3.0-5.fc45` | GPIO reads, output readback, supply control, and MCU wake pass. SSI returns a valid empty header with status zero. Runtime release 4 repeats this check at boot. Normal reboot and phone health checks pass. | Firmware startup, payload receive, GNSS class, gpsd, and satellite fix. |
| `pixel6a-modem` | `7.3.0-10.fc45` | Kernel 8 passes native CP boot. SIM identity and operator reads, carrier selection, home LTE registration, modem-bound DNS and HTTPS, and SMS sending and reception pass. Runtime release 11 requires the native packet queues. | Calls, IMS, 2G packet service, and long-term stability. |

The corrected vibration RPM was built in
[COPR build 11598624](https://copr.fedorainfracloud.org/coprs/build/11598624).
Its signature passed on the host and phone. The code gets an adapter
reference after the I2C scan releases its lock. The recovery timer
restarted the phone after the first blocked probe. Shutdown needed extra
time because that probe was blocked in the kernel.

Kernel release 1 has Samsung GPIO input and output direction handlers.
It has no direction-read handler. Kernel release 3 adds direction reads
for GS101 PERIC banks. Keep the preparation driver checks.
The corrected kernel reached Fedora in the RAM boot test. Vibration GPIO
direction and restoration checks passed. The repeated GNSS check reached
host request on GPA6, where direction reads remain unsupported in release 3.

The initial kernel has RTC class, GNSS class, WWAN, and memoryless force
feedback support disabled. Release 5 enables the RTC class for manual
read-only tests. The RTC preparation module does not set boot
time. After recovery, the system clock returned to the image build time.
RPM rejected the newer signature until the system clock was set from the
host. The signature then passed. No signature check was bypassed.
Native interfaces need a separate kernel build and device tests.

The initial preparation results do not prove camera capture, satellite
reception, or modem operation. The later manual vibration test passed. No automatic startup was added
for the five test packages.

## Vibration tests

On 27 December 2026, COPR built the corrected kernel and vibration RPMs:

| Package | Version and release | Build |
| --- | --- | --- |
| `kernel-pixel6a` | `7.3.0-3.fc45` | [11598885](https://copr.fedorainfracloud.org/coprs/build/11598885) |
| `pixel6a-vibration` | `7.3.0-8.fc45` | [11600495](https://copr.fedorainfracloud.org/coprs/build/11600495) |

Kernel release 2 failed during GPIO registration. The new direction
callback read a GSA register that belongs to secure firmware. The saved
kernel log shows an SError in `samsung_gpio_get_direction` from
`gpiochip_add_data_with_key`. Release 3 enables the callback only for
GS101 PERIC banks (`gpp*`). The failed release 2 build was removed from COPR.
The kernel ABI and configuration remain unchanged.

A kernel RPM upgrade also replaced the module index with an index that
omitted external modules. This stopped four device services. Running
`depmod -a` restored module lookup and the services. Release 3 rebuilds
the index in `%posttrans`. Its device installation passed without manual
index repair.

Both corrected RPM signatures passed on the host and phone. They are
installed on the phone. The corrected kernel reached Fedora in RAM. SSH, Phosh, CPU protection,
charge policy, display, GPU, and protected audio started. The boot-slot
confirmation service rejected the different kernel in the installed
`boot_a` image. This is expected during this RAM test. The installed boot
partition remains unchanged.

The manual extraction tool installed five checked CS40L26 firmware files
from retained vendor. It kept `super` read-only. No proprietary firmware
was added to Git, COPR, or builder inputs. The native driver was loaded for the manual test and then unloaded.
No vibration startup service was added.

The rootless boot build selected exactly kernel release 3. Header version
4, compressed kernel and initramfs checks, and the AVB hash check passed.
The later Fastboot RAM boot passed. The phone reached Fedora and Phosh.

The first identification read returned no I2C acknowledgement. The reset
test stopped because reset was already released. Release 5 asserts reset
first, keeps the trigger low, and restores either saved reset level.
Identification then read `0x40a260`, revision `0xa1`, and power control zero.
Both GPIO directions and output values returned to their saved state.

Native startup first failed during a 4096-byte firmware write. The I2C
controller has no clock-frequency property, so it uses the 100 kHz default.
The write needs more than 300 ms. The driver timeout is 100 ms.
Release 7 limits the firmware writer to 128-byte chunks. The I2C bus
ignores the earlier regmap configuration limit, so the limit is set in
`CL_DSP_MAX_WLEN` instead.

Native startup then passed. Stock firmware 7.2.81, the input device, and
14 RAM waveforms were available. The standard rumble upload, play, stop,
and erase sequence completed for one 50 ms effect at no more than ten
percent gain. Firmware heartbeat advanced and vibration state returned
to idle. No output error was logged. Node removal restored GPIO state.
Managed IRQ removal then logged power management error -13. The driver
disabled power management before managed IRQ resources were released.
Release 8 removes the requested IRQ handlers and regmap IRQ chip first.
The repeated release 8 test passed without IRQ cleanup errors. A second
startup and removal test also passed without another output pulse.
SSH, Phosh, CPU protection, charge policy, and protected audio remained
active. The separate recovery timer was stopped after those checks.

The user confirmed the repeated 100 ms pulse at no more than ten percent
gain. Upload, play, stop, erase, and driver removal passed. Heartbeat
advanced and vibration state returned to idle. GPIO state was restored.
SSH, Phosh, CPU protection, charge policy, and protected audio stayed active.
No automatic startup was added. Normal startup, desktop feedback, full
output gain, and suspend remain untested.


## GNSS GPIO and stock interface checks

On 27 December 2026, the repeated GPIO test used kernel release 3.
PERIC direction reads passed. Host request uses GPA6, which still had no
get-direction callback. The kernel returned EOPNOTSUPP before the wake
or receive test. The modules were removed. USI5, I2C5, UART5, and SPI5
returned to `disabled`. SSH, Phosh, CPU protection, charge policy, and
protected audio stayed active. The recovery timer was stopped.

Kernel release 4 adds GPA6 to the direction-read scope. GSA stays excluded.
GNSS release 2 requires that kernel and reports each GPIO direction and
logical value. Both signed builds passed:

| Package | Version and release | COPR build |
| --- | --- | --- |
| `kernel-pixel6a` | `7.3.0-4.fc45` | [11600512](https://copr.fedorainfracloud.org/coprs/build/11600512) |
| `pixel6a-gnss` | `7.3.0-2.fc45` | [11600513](https://copr.fedorainfracloud.org/coprs/build/11600513) |
| `pixel6a-gnss` | `7.3.0-4.fc45` | [11600598](https://copr.fedorainfracloud.org/coprs/build/11600598) |
| `pixel6a-gnss` | `7.3.0-5.fc45` | [11600623](https://copr.fedorainfracloud.org/coprs/build/11600623) |

Their signatures passed on the host and phone. Both RPMs are installed.
The rootless boot build and image checks passed. Kernel release 4 reached
Fedora and Phosh in the Fastboot RAM test. Its running build ID matches
the installed image. The installed boot partition remains unchanged.

All four GPIO direction reads passed. Each line was an input. The logical
values were `0,1,0,0` for MCU request, standby, MCU response, and host
request. The wake test returned `ETIMEDOUT`. It restored GPIO state and
removed both test modules. USI5, I2C5, UART5, and SPI5 returned to
`disabled`. SSH, Phosh, CPU protection, charge policy, and protected audio
stayed active. The recovery timer was stopped. SSI receive was skipped.

The stock inventory read retained `vendor_a` from `PARTLABEL=super`.
It found `gps.xml`, `lhd.conf`, and `scd.conf` under `/etc/gnss`, and the
Android `lhd`, `gpsd`, and GNSS HAL files under `/bin/hw` and `/lib64/hw`.
The saved stock Device Tree confirms the GPIO wiring and SPI feedback
delay one. Stock GPS settings specify a 250 ms delay after standby release.
Google retries MCU request after each 20 failed response polls. The new
test RPM includes these settings and checks the driven GPIO values.
It still uses a bounded wake test and restores GPIO state on error.

Release 4 passed its COPR build and signatures on the host and phone.
Its repeated read-only GPIO test passed. The wake test
confirmed output direction and the driven MCU request and standby values.
It still returned `ETIMEDOUT` after 100 polls and four request retries.
GPIO restoration, controller removal, and phone health checks passed.

The native GNSS core, RF, and auxiliary supplies are disabled. Their
configured voltages are 1.2 V, 1.8 V, and 1.8 V. Google's stock Device Tree
keeps the corresponding S2MPG11 LDO9S, LDO10S, and LDO11S supplies on.
Release 5 adds manual supply control and saved-state checks. It does not
change voltage settings or normal startup.

Release 5 passed its signed COPR build. Its signatures passed on the host
and phone. It is installed. GPIO reads passed. With the three supplies
enabled, MCU wake passed on the first poll. This confirms that missing
GNSS power control blocked wake. The separate SSI test also passed its
handshake and read a header with status zero and length zero. It received
no payload. No firmware or application command was sent.

The test restored GPIO state and all three supply enable states. The
supplies returned to disabled. Both modules were removed, and all four
controller nodes returned to disabled. SSH, Phosh, CPU protection, charge
policy, and protected audio stayed active. The recovery timer was stopped.
The manual Device Tree overlay still logs property memory leak warnings
on removal. No automatic GNSS startup was added. Firmware startup, payload
receive, the GNSS class, gpsd integration, and a satellite fix remain open.

Runtime `1.0-4.fc45` adds the persistent startup check. COPR build
[11600767](https://copr.fedorainfracloud.org/coprs/build/11600767) and all
runtime tests passed. RPM signatures passed on the host and phone.
The tested kernel release 4 was installed in `boot_a`. Userdata and vendor
boot were not changed. `pixel6a-gnss-check.service` passed when first
enabled and ran automatically after a normal reboot. It checks the running
kernel build ID before GPIO access. It restores GPIO and supply state and
removes both test modules. SSH, Phosh, CPU protection, charge policy, and
protected audio started. No system services failed. No recovery timer
remained. Firmware startup and a satellite fix remain open.

Only file metadata and startup settings were recorded. The temporary
vendor copy was removed. The super partition remains unchanged. Google uses the BBD
transport with Android LHD. These files do not provide a Linux GNSS
class device. Firmware startup and a satellite fix remain separate work.

## RTC class tests

The repeated RTC latch test passed on 27 December 2026. Control was binary
24-hour mode. Both samples were valid, and seconds advanced. The reported
UTC date was current. The module was removed. Phosh and protection checks
passed, and the recovery timer was stopped.

| Signed package | Version and release | COPR build |
| --- | --- | --- |
| `kernel-pixel6a` | `7.3.0-5.fc45` | [11600777](https://copr.fedorainfracloud.org/coprs/build/11600777) |
| `pixel6a-rtc` | `7.3.0-2.fc45` | [11600792](https://copr.fedorainfracloud.org/coprs/build/11600792) |

Both COPR builds and signatures passed. Both test RPMs are ready. Kernel
release 5 enables the RTC class, sysfs, and device interface. Automatic
hardware-to-system clock reads, system-to-hardware writes, and update IRQ
emulation remain disabled. The RTC RPM adds a manual `interface=1` option.
It requires the read latch and valid advancing samples before registration.
The separate child device owns its RTC class resources. It supports only
time reads. Time setting, alarms, reset controls, and startup remain open.

The rootless RTC boot build and image checks passed. The image is
`build/rtc/boot-kernel5.img`. Fastboot RAM boot reached Fedora. The signed
test RPMs were installed after boot. The running kernel build ID matched
the installed kernel. GNSS, Phosh, and protection service checks passed.
The boot-slot confirmation service rejected the unchanged `boot_a` image.
This is expected during the RAM test.

The release 2 snapshot test passed. Two separate class load, read, and
remove tests also passed. `/dev/rtc0` and sysfs reported valid UTC time.
Repeated `RTC_RD_TIME` ioctls advanced by one second and agreed with sysfs.
No alarm attribute was present. Each removal removed the class device and
device node. No kernel warning or fault appeared during these tests.
Phosh and protection checks passed after each test. Recovery timers were
stopped after cleanup. No time or alarm setting was tested.

The installed `boot_a` still contains kernel release 4. After the RAM
tests, the installed kernel and RTC RPMs were restored to releases 4 and 1.
The normal boot keeps its tested package versions. No RTC startup policy
was added. The signed release 2 RPM and RAM image remain available for the
next RTC stage.

The return to normal boot passed. The kernel build ID matched the installed
image. GNSS startup ran automatically and passed. Phosh, protected audio,
CPU protection, and charge policy were active. No system services failed.
No RTC class device, test module, or recovery timer remained.

### Persistent read-only RTC startup

Runtime `1.0-5.fc45` passed signed COPR build
[11600898](https://copr.fedorainfracloud.org/coprs/build/11600898).
All 47 local runtime tests passed. The RPM signature passed on the host and
phone. The image requirements now select runtime release 5, kernel release
5, and RTC release 2. The runtime owns the service, helper, and preset.

The tested boot image was flashed to `boot_a`. Userdata and vendor boot
were unchanged. The signed kernel and RTC RPMs were installed. The running
kernel build ID matched the installed kernel. RTC startup passed with a
recovery timer. A normal reboot then started the RTC interface automatically.
`/dev/rtc0` stayed available. Repeated read-only ioctls agreed with sysfs
and showed advancing UTC time. GNSS startup and boot-slot confirmation
passed. Phosh and protection services were active. No system services
failed. No recovery timer remained. The RTC module stays loaded at idle.

The service does not set the system clock, hardware time, or alarms.
Automatic kernel clock reads and writes remain disabled. Boot time policy,
time setting, alarms, and backup power remain open.
A repeated service start also passed with the existing module loaded.

## Camera clock and PMIC checks

Camera `7.3.0-3.fc45` passed signed COPR build
[11600906](https://copr.fedorainfracloud.org/coprs/build/11600906).
Both modules compiled and linked with Clang and `W=1` against kernel
release 5. RPM signatures passed on the host and phone. The RPM was
installed separately. The image builder does not include this manual test
package. Each test used an independent 180-second recovery timer.

The pinned stock Bluejay Device Tree selects these sensor clocks:

| Sensor | Output | Required rate | Reported current rate |
| --- | --- | --- | --- |
| Rear IMX363 | CIS_CLK3 | 26 MHz | 24.576 MHz |
| Rear IMX386 | CIS_CLK0 | 24 MHz | 24.576 MHz |
| Front IMX355 | CIS_CLK1 | 24 MHz | 24.576 MHz |

The read-only audit covers CIS_CLK0 through CIS_CLK3. All select `oscclk`
at 24.576 MHz. Requests for 24 MHz and 19.2 MHz round to 12.288 MHz.
A 26 MHz request rounds to 24.576 MHz. Each mux has eight parents, and
the checked divider range is 1 through 32. All three exact-rate parent
masks are zero for every output. These are kernel clock readings. They
do not prove physical pin output. No clock parent, divider, gate, PLL,
sensor reset, or sensor supply was changed.

The separate stock PMIC test passed. Its matrix read zero. All GPIO outputs
returned to zero, and direction returned to 63. Both modules were removed.
No kernel warning or fault appeared during the tests. Phosh, protected
audio, CPU protection, charge policy, GNSS, and persistent RTC checks
passed. No system services failed. No recovery timer remained.

Camera capture remains blocked by sensor clock rates and the unfinished
sensor supply and pipeline support. Changing only the mux cannot give the exact
rates from these current parents. The spare PLL is shared with memory and
CORE paths. Its reported rate is 2.39616 GHz on this image. Do not change it
from a camera helper. Clock and firmware ownership must be checked first.
Sensor power, identification, CSI, ISP, and capture remain separate stages.

## Modem resource checks

Modem `7.3.0-2.fc45` passed signed COPR build
[11601022](https://copr.fedorainfracloud.org/coprs/build/11601022).
The module compiled and linked with Clang and `W=1` against the exact
stable kernel ABI. The offline SIT vectors and buffer limits passed.
RPM signatures passed on the host and phone. The RPM was installed
separately. Two manual load, check, and removal tests passed on kernel
release 5. Each test used an independent 180-second recovery timer.

| Resource | Result |
| --- | --- |
| Native SPI9 at `0x10d20000` | Present. The USI parent and SPI controller are disabled. No driver is bound. |
| SPI9 clock handles | Both resolve. Mask 3, errors `0,0`. No rate read or clock enable was done. |
| Modem PCIe channel 0 at `0x11920000` | No native controller node or endpoint. |
| Native HSI1 clock provider | Absent. TOP clock outputs alone do not provide the local HSI1 clocks. |
| CP interface | No native node. |
| Four named CP memory regions | No native nodes or early reserved-memory records. Both node masks are zero. |
| Inherited CP physical reservations | All four are present. Flat reservation mask 15. `/proc/iomem` lists all four ranges as reserved. |
| Synthetic SIT codec | Passes. No modem data was exchanged. |

The old controller check used an invented compatible string. The new
check uses the stock channel 0 ELBI address. It does not select the
working Wi-Fi controller on channel 1. Linux SPI bus numbers are assigned
at startup. The test identifies stock SPI9 by its native Device Tree path.

The stock-to-native Device Tree handoff already preserves CP physical
reservations. Keep them when adding native named memory nodes. Missing
node records do not mean these physical ranges are free. A runtime overlay
cannot create early reserved-memory records or reserve memory already in use.

The PCI list stayed unchanged. Wi-Fi stayed connected. No kernel warning
or fault appeared during either test. Phosh, protected audio, CPU protection,
charge policy, GNSS, persistent RTC, and boot-slot confirmation checks
passed. No system or user services failed. No recovery timer remained.
The modem module stayed unloaded. No modem power, reset, PCI configuration,
firmware, shared-memory data, or mailbox state was written.

The next kernel stage must add and test the native HSI1 clock provider,
PCIe channel 0 resources, and CP memory nodes. SPI9 activation and cleanup
need a separate test. Protected CP control, authenticated boot, mailbox,
DMA queues, WWAN ports, calls, and mobile data remain open. No automatic
modem startup or image dependency was added.

## Wi-Fi suspend work, 27 December 2026

The fresh image uses `pixel6a-wifi-vendor-7.3.0-3.fc45.aarch64`.
Two USB tests used the configured `freeze` mode and timed reboot recovery.

| Test | Result |
| --- | --- |
| First suspend | The system resumed. The driver cleared its saved PCI state flag. Linux reported the saved-state warning and inaccessible root ports. Wi-Fi reconnected. |
| Second suspend | The modem CP interface rejected `suspend_noirq` with `-EBUSY`. Wi-Fi reconnected afterward. No Wi-Fi wake-lock failure was recorded in these two tests. |

The Wi-Fi source change keeps the GS101 link on during suspend-to-idle.
It also keeps the saved D0 state flag for Linux sleep callbacks.
The firmware suspend request and endpoint D3hot state remain active.
Deep suspend and the modem channel keep their previous behavior.
Signed Wi-Fi release 5 passed COPR build
[11602587](https://copr.fedorainfracloud.org/coprs/build/11602587).
Its exact kernel ABI check and signature check passed.
The first release 5 suspend cycle passed with the modem enabled.
Wi-Fi reconnected, and three small gateway packets passed.
The Wi-Fi saved-state warning and root-port power error were absent.
The modem root-port and UFS resume errors remained.
The second release 5 cycle resumed after the user pressed Power.
System statistics show two returns and no suspend errors. The firmware
trap and the five-second `excess_pm_period` timeout remain. Wi-Fi
reconnected, and three small gateway packets passed afterward.
The display wake helper queried Phosh while `user.slice` was frozen.
Its three-second D-Bus timeout stopped the helper. It restarted two seconds
later. The user reported a screen return after five to seven seconds.
At 20:27:44 UTC, wake began. The session thawed at 20:27:49 UTC.
The recovery reboot was refused while suspend was still in progress.
Its diagnostic failure was cleared. It did not reboot the phone.
No system unit was failed after cleanup. Keep Wi-Fi suspend partial.
Runtime release 21 requires Wi-Fi release 5. It updates the existing clock
floor after a verified runtime upgrade. Release 22 keeps this clock fix.
The builder now requires runtime 22, which requires Wi-Fi release 6.
Do not mark suspend ready from one successful cycle.
Release 6 passed signed COPR build
[11602684](https://copr.fedorainfracloud.org/coprs/build/11602684).
It replaces the unused Android early-suspend hooks with Linux
firmware suspend and resume settings. Runtime release 22 waits for session
thaw before a screen request and retries temporary D-Bus failures.
Four local wake-helper checks passed. Runtime release 22 passed signed
COPR build [11602688](https://copr.fedorainfracloud.org/coprs/build/11602688).
Both signed RPMs installed. A normal reboot passed without a manual clock
correction. RPM verification, Wi-Fi, Phosh, and ModemManager startup passed.
No system units failed.

Three release 6 cycles returned after about one, one, and eight seconds.
All applied and restored the firmware sleep settings. Three small Wi-Fi
gateway packets passed after each cycle. No cycle reported a firmware
trap, command timeout, Wi-Fi saved-state warning, or display helper failure.
Modem wake work was pending during all three returns. This does not identify the first wake interrupt. The third test temporarily
stopped ModemManager. It was started again after the test. No kernel
driver was unloaded. All diagnostic recovery timers were stopped.
These short cycles do not confirm longer sleep or physical screen wake.
Automatic suspend remains disabled.
The modem callback and the UFS resume error need separate review.

## Earlier suspend tests

On 26 December 2026, the user ran two manual suspend attempts.
The configured sleep mode is `freeze`, which uses `s2idle`.
These tests do not qualify deep suspend.

| Start time, UTC | Result |
| --- | --- |
| 22:46:42 | Systemd completed suspend and returned at 22:47:01. The user could use SSH after resume. Wi-Fi reported a PCI state warning and a firmware crash during resume. |
| 22:47:17 | Suspend failed. Wi-Fi device `0000:01:00.0` returned `-1` because a wake lock was held. Systemd reported `Operation not permitted`. |

Kernel statistics report one successful attempt and one failed attempt.
The failed step is device suspend. The failed device is the Wi-Fi endpoint.
The error comes from `dhdpcie_pci_suspend` in `bcmdhd4389`.
The exact cause of the first Wi-Fi firmware crash is not confirmed.

After both attempts, SSH, Phosh, CPU protection, charge policy, and
protected audio services were active. No user service failed.
`systemd-suspend.service` remained failed after the second attempt.
No software or startup setting was changed for these tests.
Keep suspend readiness partial. Fix and repeat Wi-Fi suspend and resume
before enabling automatic suspend.

## Physical validation

The current physical test results are in [supported functions](#supported-functions).
Vibration startup and incoming-call feedback are now automatic and tested.
Modem startup, LTE data, SMS, and native call audio are tested. RTC has
an automatic read-only interface. Camera capture and the full GNSS
interface need implementation. Charging thresholds, Bluetooth headset
microphone input, and the other tests in [fix order](#fix-order) remain open.

On 27 December 2026, the user confirmed Bluetooth headset audio.
The user also confirmed browser microphone input through YouTube voice
search. This does not identify which microphone the browser selected.
Bluetooth headset microphone input remains untested.
On 27 December 2026, the user confirmed NFC target detection with
`nfctool`. One physical scan found a tag. Repeat after tag removal.
Two later read-only tests read raw card directory data. NDEF reading and
other NFC functions remain untested.

## NFC tag test

The phone controller uses Linux NFC/NCI. It registers as `nfc0`.
It is not a PC/SC reader. `pcscd` and `pcsc_scan` do not test this path.
Use the Fedora `neard-tools` package and its `nfctool` command.
On 27 December 2026, controller enable, initialization, a five-second
initiator poll, and disable passed. The user then ran
`nfctool -d nfc0 -1 -p`. It reported `Targets found for nfc0` and one tag.
This confirms physical target detection. Tag type and data were not recorded.

Run these commands as root on the phone:

```sh
dnf5 install neard-tools
nfctool --list
nfctool -d nfc0 --enable
nfctool -d nfc0 --poll=Initiator
```

Hold a known ISO-DEP tag against the back of the phone, between the camera
area and the center. Look for a target discovery event. Polling can end
after detection. If it stays active, press Ctrl+C.
Then turn the controller off:

```sh
nfctool -d nfc0 --disable
```

Remove the tag and repeat once. The current driver does not advertise
MIFARE or ISO 15693 support. Use a supported tag for this first test.
Target discovery does not qualify NDEF reading, payments, or card emulation.

### Repeat-scan timeout

The user later reported `Connection timed out` during repeat polling.
`neard` was active on the same adapter. A controlled failure trace showed
`CORE_SET_CONFIG` queued to the transport. The IRQ count stayed at 251.
No NCI reply was recorded for that request. The trace does not prove
whether the I2C write completed or why the controller did not reply.

The driver limits its RX header log rate. A missing header line alone
does not prove a missing frame. An increased IRQ count alone does not
prove a valid NCI response. Temporary NCI core logs checked the responses.

Stopping `neard` and reloading `pixel6a_st21nfc` restored polling.
The first scan then received both successful configuration replies and
detected a tag. Three separate enable–poll–disable cycles passed without
a module reload. Two further scans passed with the controller left
powered, including a 15-second gap. All six scans detected a target.
These detection scans did not test peer data transfer or tag data reading.

Both daemon state and driver state changed during recovery. The exact
cause of the earlier stalled state is not proved. `neard` integration
remains unqualified. No driver code or persistent startup setting changed.
Temporary debug logging and recovery timers were removed. The controller
was disabled after the tests. SSH, Phosh, and protection services stayed active.

Use one user-space controller for these tests. If `neard` is running,
stop it before using `nfctool`:

```sh
systemctl stop neard.service
```

If the controller remains stalled, the tested recovery sequence is:

```sh
nfctool -d nfc0 --disable
modprobe -r pixel6a_st21nfc
systemctl restart pixel6a-nfc-setup.service
nfctool -d nfc0 --enable
nfctool -d nfc0 --poll=Initiator
```

After detection, disable the controller. Do not use `neard` D-Bus power
commands during a standalone `nfctool` test.

### Raw card data reading

On 27 December 2026, a temporary Python tool used a Linux `AF_NFC`
`SOCK_SEQPACKET` socket to send read-only ISO-DEP commands to the user's
card. `neard` stayed stopped during the tests.

The standard NDEF application selection returned `6A82` (not found).
Selection of the contactless directory `2PAY.SYS.DDF01` returned a
40-byte response with status `9000` (success). Two separate scans and
reads passed. This confirms raw card data exchange. It does not qualify
NDEF reading or payment functions.

The tool did not decrypt or interpret the response. It saved the bytes
only on the phone, under `/var/tmp/pixel6a-tests/`, with file mode `0600`.
No card data was copied to Git. NFC was disabled after each test.
SSH, Phosh, and protection services passed their checks. The recovery
timer was stopped. No driver code or startup setting changed.

## Test limits

The Pixel 6a has no hardware support for USB-C display output.
Do not add a driver for this function. The Phosh power menu has a Suspend
button for manual tests. Keep automatic suspend disabled until suspend
and resume pass. SELinux uses permissive mode. Enforcing mode remains open.

For physical tests, record what you see or hear on the phone.
A compositor capture does not prove panel output.
A decoder node does not prove video playback.
Record failures and skipped tests.

The normal image has no hardware test recovery timer.
Stop each test timer only after SSH, Phosh, and protection checks pass.
Keep the charge policy timer active during normal use.

## Modem SPI startup

The signed modem `7.3.0-4.fc45` RPM passed COPR build
[11601345](https://copr.fedorainfracloud.org/coprs/build/11601345).
The public Google CP interface port compiled and linked for the exact kernel
ABI. It uses the headers and `Module.symvers` from the PCIe development RPM.
Seven Python tests check download frames, checksum commands, ioctl sizes,
SIT reply matching, and private input bounds. The C SIT frame tests also pass.
These offline tests do not qualify CP firmware boot or mobile data.

The manual SPI-only test passed on kernel release 5. Native SPI9 became
`spi2`. The `cpboot_spi` driver bound to `spi2.0`. The test did not start
PCIe or transfer modem firmware. Phosh, protected audio, CPU protection,
charge policy, RTC, GNSS, and boot-slot checks passed. No service failed.
A normal reboot removed the overlay and test modules.

The stock input reader passed on the phone. Firmware section checksums and
private input sizes passed. It reads `modem_a`, `efs`, `persist`, and
`modem_userdata` without writes. It reads bootloader handover fields on the
phone. Private inputs stay under `/run/pixel6a-modem` with directory mode
`0700` and file mode `0600`. No firmware or device identity is in Git or COPR.
The stock NV sidecar checksum format is not known. No NV checksum result
is claimed.

Kernel release 6 did not restore USB in its first RAM test. The saved kernel
was restored. Kernel release 7 removes the new automatic modem GPIO direction
reads and retains the HSI1 and CP memory resources. Its RAM test passed USB
startup. HSI1 is active, both SPI clocks resolve, and both named CP memory
masks are 15. Phosh, protected audio, CPU protection, charge policy, GNSS,
and RTC checks pass. No service failed after desktop recovery.

The kernel GPIO registration path reads each GPIO direction when a driver
provides that callback. Removing the new modem direction reads restored USB.
No kernel 6 panic record was available, so the exact blocked read is not proved.

The first manual PCIe probe on kernel release 7 failed before CP power.
Its configuration address and memory window are outside the SoC bus range.
Kernel release 8 moves the controller below the root bus, as the tested
Wi-Fi controller does. Its RAM boot passed. The PCIe window resolves to
`0x40000000..0x40feffff`. The root port and SPI boot client start.
Phosh, RTC, GNSS, protected audio, CPU protection, and charge policy pass.

The CP interface probe created the boot, file, SIM, and network ports.
SIM 0 uses `/dev/umts_ipc0`. The first test used the wrong port name.
CP power and the 65,360-byte SPI boot transfer passed. PCIe found the
`144d:a5a5` modem endpoint on domain 1. The CP endpoint driver then matched
a Samsung root port on domain 0. It changed BAR resources and used a
missing upstream port. The kernel reported a fault during the boot ioctl.
The signed kernel 5 RPM was restored before recovery.

Modem release 7 restricts the probe to the modem endpoint on domain 1.
It keeps the BAR address and size assigned by Linux. It also uses the
explicit per-CPU receive workqueue flag required by Linux 7.3.
Local checks and the repeated signed release 7 test passed. The CP endpoint bound at
`0001:01:00.0`. All seven firmware download stages and their responses passed.
The CP changed from `BOOTING` to `ONLINE`. Baseband and SIM status queries
returned real successful responses. The boot port remains open. The test
client closes the SIT port so the modem control service can own it.

The full SIT ModemManager test detects and enables one modem. Radio power
and automatic network selection requests pass. The SIM is present and its
header reports the ready state. It has not registered on a network.

The S5123 SIM card response omits one final padding byte. The SDK expected
143 bytes for one application; the phone returned 142. The signed
`libsamsung-sit-0.1.0-2.fc45` RPM accepts both formats. Its regression tests
and live SIM status test pass. The SDK also expected a USIM TLV file record.
S5123 returns the standard flat 15-byte record. The metadata read for EF_IMSI
returned status `9000`, file size 9, and transparent structure. Library release
3 adds this format with file and record size checks. Its COPR tests and live
SIM identity read pass. ModemManager selects a carrier configuration and
registers on the network. The current SIM reports roaming registration.
The SIM operator identifier remains empty. Mobile data testing was stopped
at the owner's request. Mobile data, calls, and SMS remain unqualified.

Stock modem inputs and carrier files remain read-only. Private state stays
on the phone. No subscriber data, calibration, firmware, or SSH key is in Git.

The new native nodes also changed Device Tree phandle numbers. The previous
display overlay used fixed numbers and failed its startup comparison. Runtime
`1.0-6` and runtime modules `1.0-2` use checked exported symbols for display
and GPU references. Their signed COPR builds are
[11601406](https://copr.fedorainfracloud.org/coprs/build/11601406) and
[11601404](https://copr.fedorainfracloud.org/coprs/build/11601404).
The symbolic templates match the live tree, native display and GPU checks
pass, and the desktop runs on kernel release 7.

CP boot and communication pass. Persistent startup must keep the file service
ready before CP boot and release the SIT port before ModemManager starts.
The builder does not create a mobile data profile. Configure the APN for your SIM.

## Persistent modem startup

Signed modem release 8 passed COPR build
[11601666](https://copr.fedorainfracloud.org/coprs/build/11601666).
Signed runtime release 9 passed COPR build
[11601770](https://copr.fedorainfracloud.org/coprs/build/11601770).
The builder now requires kernel release 8 and runtime release 9.

The normal kernel 8 boot image was installed in `boot_a` after saving the
previous image. Size, checksum, kernel, partition label, and write readback
checks passed. The partition read-only flag was restored. Normal reboot
passed. Slot `a` is confirmed. Phosh, SSH, protected audio, CPU protection,
charge policy, RTC, and GNSS startup checks pass. No service failed.

Modem setup creates the bus overlay before the CP interface overlay. It reuses
attached ports. The file service opens all four ports before firmware boot.
The boot client reports systemd readiness only after successful firmware and
SIT checks. The standard ModemManager service uses the private SIT executable.
All three modem startup services and ModemManager start automatically.

Carrier files use a private persistent cache. RFS NV state can be shorter than
the full stock boot input. Runtime keeps these files separate. It preserves
the saved RFS state and uses checked stock inputs for firmware boot. Stock
partitions remain read-only. Private data stays on the phone.

### Mobile network and SMS tests

The replacement SIM registers on the home LTE network. SMS sending passes,
and the recipient confirmed delivery. Three replies from the same recipient
arrived on the phone. One reply contains the original test text. No test
phone numbers or private message records are stored in this repository.

The old provider database selected an obsolete APN. The network returned
cause 33, requested service option not subscribed. The current public carrier
settings use APN `internet` and PAP authentication. NetworkManager connects
after the carrier password is stored in the private profile. The first APN
change can cause the CP to register again before a second connection succeeds.

Modem release 9 enables packet channels 181 through 210. The build had
classified them as control channels. Release 10 also builds the native packet
upload and download queues. Control messages, SMS, and bearer setup use
separate paths and can pass without packet transfer. The local object checks
and native channel test pass. Signed COPR build
[11602049](https://copr.fedorainfracloud.org/coprs/build/11602049/) passes the
protocol tests, native channel test, module link, and kernel ABI checks.
Runtime build [11602035](https://copr.fedorainfracloud.org/coprs/build/11602035/)
passes all 50 tests.

The test profile has no automatic connection or default route. DNS and HTTPS
tests bind to the modem interface and use only specific host routes. No speed
test was run. The SIM allowance is limited.

Modem release 10 and runtime release 11 are installed on the phone. Normal
reboot passes modem startup, Phosh, SSH, CPU protection, protected audio,
charge policy, and slot confirmation. No system service failed. The native
packet upload and download queues are present.

The LTE test passes a carrier DNS query and HTTPS status 204 through `rmnet1`.
The successful test used 9,215 interface bytes. Total interface traffic in
this boot was 9,495 bytes. No speed test was run.

The private phone profile is `pixel6a-mobile`. It uses manual connection and
metered data. Mobile data is disconnected after the test. After the initial
APN change, the CP can register again and the first connection can fail.
A second connection passed. Calls, IMS, 2G packet service, and long-term
stability remain unqualified.

To enable or disable the tested profile on this phone:

```sh
nmcli connection up pixel6a-mobile
nmcli connection down pixel6a-mobile
```

Use the current carrier APN and authentication settings for another SIM.
Do not copy private network profiles, SIM data, or message records into Git.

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

Kernel 18 also passes ten NFC polling cycles and a ten-second hardware H.264
decode of all 300 Full HD frames. RTC time reads pass after both normal boot
and restoration from a manual native-driver read test. The native RTC child
has alarm IRQ resource 128. Alarm writes and wake handling remain open.
See the [unattended review](unattended-driver-review.md) for the source gaps
and local test results.

## Kernel 18 Wi-Fi and Bluetooth test, 30 December 2026

A 605.443-second test passes on the persistent signed kernel. Ten Wi-Fi
scans, thirty LAN echo replies, and sixty Bluetooth state checks pass.
Wi-Fi stays connected. Bluetooth discovery stops correctly. The test
uses only the local network. No cellular data, SMS, or call test is run.
Headset traffic, other Wi-Fi modes, and signed-image sleep tests remain open.

## Signed RTC and video checkpoint, 30 December 2026

Signed RTC 4, MFC 3, GStreamer V4L2 4, and runtime 36 are installed.
Normal reboot passes on kernel 18. Nine awake RTC alarms produce native
IRQ 128 and RTC events. Checked writes and native startup pass. All test
alarms are cancelled. Sleep wake and backup retention remain open.

H.264, HEVC, VP8, and VP9 each pass 900 Full HD frames. H.264 and HEVC
resolution changes pass. Ten-bit HEVC and VP9 pass 300 frames each and
native P010 pixel comparisons. All four signed codecs recover after
stopped and truncated streams. Desktop playback, more profiles and
damaged streams, and decoder state across sleep remain open.

The old RTC preparation driver had no checked alarm interface. The MFC
qualification patch exposed H.264 only. GStreamer lacked Samsung PM12
capture mapping. The RPM updates correct these gaps. Runtime 36 owns the
MFC and plugin dependencies. The builder requires runtime 36 for future
userdata images.

Phosh, slot confirmation, modem registration, Wi-Fi, Bluetooth, and
protection checks pass. No system service fails. New checked kernel, UFS,
PHY, modem PCIe, and Wi-Fi fault counts are zero. Known startup notices are
counted separately. Eight further CPU guard policy tests pass locally.
No physical heat test or CPU limit change is used.

See [the unattended report](unattended-driver-review.md#native-rtc-alarms-and-video-codecs-30-december-2026)
for signed build links and test details. GNSS firmware startup, camera
clock control, and dynamic GPU rates remain implementation work.


## Other missing interfaces

On 30 December 2026, the phone exposes no Linux IIO device. The installed
iio-sensor-proxy service is inactive. Accelerometer, gyroscope, compass,
automatic brightness, and proximity support are not qualified. Identify
the stock sensor transport and Linux interface before adding startup.
This result does not show whether the physical sensors are powered off.

Fingerprint packages fprintd and libfprint are absent. No fingerprint
driver or authentication path has passed. Package installation alone
would not prove hardware support. Check the stock transport and secure
service requirements first. Keep these gaps in the sleep power review.


Read-only stock inspection identifies sensors.usf.so, libsensorsuez.so,
the sensor multihal service, and the generic context-hub service. The USF
library names display_info, hall_effect_service, magcc, and uinput device
interfaces. This is static evidence. No sensor sample or Android service
was tested. The Goodix startup file names goodix_fp and fth_fd devices.
Their Linux driver and secure-service integration remain open.

## WLAN L1 power pair, 31 December 2026

The exact WLAN I/A RAM image and signed Wi-Fi 12 pass two USB-free
ten-minute RTC tests. Wi-Fi stays connected in both tests. Only WLAN L1
changes. Power 5 and runtime 53 keep all five unused domains off.

| WLAN L1 | Average current | Average power | Cycle time | Timekeeping suspended |
| --- | --- | --- | --- | --- |
| On | 119.9 mA | 0.486 W | 600.347 seconds | 598.770 seconds |
| Off | 192.1 mA | 0.772 W | 599.555 seconds | 598.045 seconds |

The measured saving is 72.2 mA / 0.286 W. Timer IRQ rates are 2.41 and
2.20 per second. Both RTC wakes, empty alarms, Wi-Fi returns, and all
five restored domain contexts pass. No checked kernel, Wi-Fi, UFS, or
PHY fault occurs. The modem stays registered with L1 disabled and zero
L1 sequence counts. No cellular traffic test is run.

These are single gauge samples. A 1 mAh step changes each ten-minute
estimate by about 6 mA. Temperature changes from 27.6 to 25.2 C in the
on arm and 25.5 to 24.7 C in the off arm. Repeat matched thirty-minute
tests before the final standby power claim. The remaining 0.486 W is
still high. Firmware CPU, cluster, MIF, and SoC residency checks are next.

Runtime 54 packages the WLAN-only setting before Wi-Fi firmware startup.
It checks I/A resources, clock names and IDs, the HSI2 provider, the running
kernel, and one pcie_aspm=off boot option. Missing prerequisites keep L1
off. Kernel 22 and Wi-Fi 12 are required. Five startup tests and all
existing runtime tests pass. The builder adds the tested boot option.
Signed runtime build [11633313](https://copr.fedorainfracloud.org/coprs/build/11633313)
passes. Host and device signatures pass. Kernel 22 and runtime 54 are
installed. The packaged helper, exact RAM image check, five domain
contexts, protection services, and modem policy pass. Normal signed
boot and automatic startup remain pending. Fresh userdata is building
through standard make build with kernel 22 and runtime 54.

## Fresh images, 31 December 2026

Standard rootless make build passes with kernel 22, runtime 54, Wi-Fi 12,
power 5, and camera 25. The 3 GiB userdata filesystem passes read-only
e2fsck. Its service presets and PARTLABEL=userdata fstab pass. All three
outputs belong to host UID/GID 1000. All image checksums pass. A repeated
make build skips all three outputs. The original images remain saved
for recovery. No userdata or vendor image is flashed in these tests.

The GitHub build for builder commit efa99fd also passes.
[Run 52962399993](https://github.com/BOPOHA/pixel6a-builder/actions/runs/52962399993)
builds all three images and runs its checksum checks. The earlier run
failed during COPR HTTP 503 downtime. The new run uses published runtime 54.

Kernel 22 and runtime 54 are installed on the phone. The packaged WLAN
helper and exact RAM image checks pass. Modem L1 stays off. Normal signed
boot and automatic startup still need Fastboot. The separate read-only
firmware diagnostic is ready for RAM boot after that physical step.
The remaining 0.486 W needs CPU, cluster, MIF, and SoC residency evidence
and longer matched power tests. No final standby power claim is made.

## Signed thirty-minute attempt, 31 December 2026

The normal signed kernel 22 test starts at 14:10 UTC with runtime 54,
Wi-Fi 12, power 5, camera 25, and RTC 4. USB is disconnected. WLAN L1
is enabled, and modem L1 is disabled. The modem remains registered.
The phone wakes at 14:18 UTC, before the thirty-minute RTC alarm.

The recorded cycle lasts 476.713 seconds. Timekeeping is suspended for
475.274 seconds, or 99.7 percent of the cycle. The modem sleep handshake
passes in 32 ms. The kernel then records a real CP-to-AP wake signal.
The CP wake IRQ increases by three. The Power IRQ and RTC alarm count
do not increase. The saved log does not identify the modem message.
Do not treat the wake as a proven firmware fault or mask its IRQ.

The charge counter drops by 20000 microampere-hours. The mean voltage
is 4.042343 V. The shorter interval gives a provisional whole-cycle
estimate of 151.0 mA / 0.611 W. Temperature changes from 26.8 to 25.5 C.
This is not a completed thirty-minute power test. The helper rejects
its RTC and duration checks and leaves the qualified power fields empty.
The earlier complete ten-minute WLAN L1-on sample remains 119.9 mA /
0.486 W. Do not combine these samples into a matched comparison.

The ARM timer IRQ rate is 2.404 per second. No checked kernel, Wi-Fi,
UFS, or PHY fault occurs. All five power domains restore context and
return to off. Wi-Fi and modem registration pass after wake. Protection
services and Phosh remain active. Front and main cameras each deliver
three native buffers. The alarm is cleared. The failed test unit is
cleared after its record is saved. No normal service fails.

Next, identify the modem wake event through the existing driver owner.
Keep normal network wake support. A separate read-only cluster observer
is ready for a RAM test. It has not run on the phone. The cluster and
AoC power contributions still need measurement.

## Read-only cluster RTC test, 31 December 2026

A private RAM kernel adds a read-only observer to the existing PMU
owner. It has no CPD power-control write or new register mapping. All
9423 exported core symbols and all 3065 DT properties match signed
kernel 22. It uses this builder's boot ramdisk. Header version 4,
legacy LZ4 data, and the AVB SHA-256 checks pass.

The first helper starts before camera startup finishes and stops in
preflight. No alarm or suspend sample is produced. The retry waits for
camera, audio, and power-domain startup. Its two-minute RTC test passes.
The cycle lasts 120.180 seconds. Timekeeping is suspended for 118.112
seconds. The alarm clears, Wi-Fi returns, and the boot ID stays the same.
Both cameras then deliver three native buffers. No system service fails.
USB stays connected. This test does not measure battery power.

All eight cores record 118.596 to 118.851 seconds of completed firmware
power-down ticks. Cluster counters do not advance. The observer does
not request CPD. Its event-timer ready count increases by 68 and 66 for
clusters 1 and 2. The framework-timer count increases by 63 and 60.
Thus the current event timer permits five and six extra entries.
Normal `cpuidle_enter()` updates the framework deadline. The separate
`enter_s2idle_proper()` path does not. Use a current deadline in the CPD
implementation. These counters include awake preparation and resume;
they do not assign cluster power or continuous sleep residence.

The next CPD change needs shared last-entry and first-exit state,
current per-CPU deadlines, peer status checks, CPU hotplug and reboot
handling, and complete failed-entry rollback. Keep cluster 0 excluded.
Use the empty Linux cluster tables from the verified GS101 source.
Do not copy the separate firmware sequences or add SICD in the same
change. No CPD power-control change is published or made persistent.

Normal reboot returns to signed kernel 22. The packaged kernel check
is restored. Modem registration, Phosh, Wi-Fi, protection services, and
all five unused-domain startup checks pass. No system service fails.
The private kernel diagnostics are absent. No partition is flashed.

## Private CPD prepare candidate, 31 December 2026

The next RAM candidate implements cluster power-down in the existing
GS101 PMU owner. It is off by default. Clusters 1 and 2 use a 10 ms
target and current event deadlines. Cluster 0 stays excluded. Shared
state handles the last entry, first exit, CPU hotplug, and failed-entry
rollback. Reboot and panic stop new entries. Setup finishes before CPU
PM notifier registration. The full `mem` path stays separate.

The actual PMU sequence passes 161 local error and restoration cases.
The shared state passes 29 cases. ASan, UBSan, the ARM object with W=1,
and the full kernel build pass. All 9423 core export checks and 3065 DT
property checks match signed kernel 22. The boot image uses our ramdisk.
Header 4, legacy LZ4, and AVB SHA-256 checks pass. No device CPD result
or power saving is claimed. No CPD change is published or persistent.

The RTC helper uses the existing ModemManager SIT owner. It records
bounded command metadata and restores INFO logging after the test.
The modem ACK chain is ordered on its success path. Its generic terse
layer can continue after an error, and the sleep context has a timeout.
Capture the actual ACK and wake sequence before changing modem policy.

## CPD first RAM boot and clock correction, 31 December 2026

The first CPD RAM image boots. Startup completes with no failed services.
Firmware cluster 1 count increases from 1035 to 1182. Cluster 2 count
increases from 1331 to 1505. The shared request and first-exit counters
remain balanced. Hardware, rollback, and notifier errors stay at zero.
These are awake startup observations. They establish cluster power-down
function. They do not establish suspend power.

A later review finds timekeeping warnings in the earlier read-only
observer RTC log. Its ktime_get_ns() call ran after timekeeping stopped.
The earlier functional result must retain this warning. The next CPD
image uses ktime_get_mono_fast_ns(). This API uses a fixed clock snapshot
while timekeeping is suspended. The correction builds and passes the
ARM object, kernel export, DT property, boot-header, and AVB checks.
Its two-minute RTC device test is pending Fastboot.

The private guard accepts only the two exact CPD image hashes and build
notes, plus the installed signed image. No unknown image is accepted.
No partition is flashed. No CPD change is published or persistent.

## Corrected CPD sleep test, 31 December 2026

The corrected RAM image runs with USB connected. The requested 120-second
RTC test wakes after 66.590 seconds. Timekeeping stays suspended for
64.683 seconds. The CP-to-AP wake IRQ increases by three. The RTC and
Power-key IRQ counters do not increase. The alarm clears after resume.

Firmware cluster 1 records 44 completed power-downs and 65.109 seconds.
Cluster 2 records 42 completed power-downs and 65.105 seconds. Shared
requests and first exits stay balanced. Hardware and rollback errors
stay at zero. No new timekeeping warning occurs. Both cameras deliver
three native buffers after wake. Wi-Fi and all five domain checks pass.
This proves CPD sleep function. The full RTC interval remains unqualified.
USB is connected, so this test does not measure battery power.

The existing SIT owner records a successful indication-filter response
and screen-state response status 22 before sleep and after wake. It
records no unsolicited SIT indication in this interval. This does not
identify the wake source on other modem channels. The screen command
format and status need source checks before a policy change.

The manager cancels its authorization token during cleanup. Neither
quick resume nor scan startup creates a new token. Thus logging changes
fail after resume with Operation was cancelled. The daemon remains
active with no restart. A source fix is needed; no modem reset is used.
No CPD power change is published or persistent.

## Full CPD RTC interval, 31 December 2026

The next 120-second RTC test passes on the same RAM kernel. The cycle
lasts 119.728 seconds. Timekeeping stays suspended for 118.077 seconds.
Cluster 1 records 118.554 seconds of completed power-down. Cluster 2
records 118.459 seconds. Shared requests and first exits stay balanced.
Hardware and rollback errors stay at zero. The alarm clears, Wi-Fi
returns, and the boot ID stays the same. Both cameras deliver native
buffers after wake. CPU 7 passes one offline and online cycle with
restoration checks. All five domain and protection checks pass.

The existing DEBUG logger is used because the unfixed manager rejects
new logging requests after sleep. The authorization fix passes 600
cleanup and resume cycles with the real GLib library under ASan and
UBSan. COPR build 11634058 compiles package release 3 from commit
64822ef. Device validation of that package is pending.

USB stays connected. No battery power result is assigned to this test.
The third short RTC repeat is in progress. CPD is not yet persistent.

## CPD repeat and source build status, 31 December 2026

The third RTC test passes. The cycle lasts 119.654 seconds, with
118.052 seconds of timekeeping suspension. Cluster 1 records
118.435 seconds of completed power-down. Cluster 2 records
118.331 seconds. Shared state and hardware error checks pass.

CPD source commit d00af3d starts COPR kernel build 11634119. Its source
RPM is release 23. The manager authorization source is commit 64822ef.
The first manager build 11634058 uses an old COPR commit and produces
release 2. It does not contain the fix. The package source branch is
changed to main. Corrected build 11634129 must produce release 3.

A thirty-minute USB-free CPD test starts at about 16:09:45 UTC. The
RTC alarm will wake it. No SSH traffic is sent during the sleep window.
The result is pending. No CPD battery saving is claimed yet.


## Signed CPD and bounded diagnostics, 31 December 2026

Kernel release 23 and modem tools release 3 pass COPR builds and signature
checks. The kernel source contains the tested CPD change. Its signed
normal boot still needs device validation. The current phone test uses
our private CPD RAM image. The thirty-minute USB-free power result is
pending. Do not assign a CPD power saving before that result.

Modem release 18 adds a default-off receive trace through the existing
CPIF owner. AoC release 4 checks timed-read failures. Local tests pass.
COPR builds 11634153 and 11634152 are in progress. Neither new module is
installed on the phone. The FF1 reply mismatch remains open.

The stock Linux SICD entry and save tables are empty. Its caller still
needs timer, cluster, idle-IP, and ACPM guards, wake masks, and first-exit
cleanup. The firmware-only tables are separate. Do not send ACPM IPC
from the IRQ-disabled CPU PM path. Keep SuspendState=freeze.


## Remaining SICD integration checks

The native PCIe port removed the stock idle-IP registration and updates
in patch 0058. The imported power-on path previously marked the controller
busy. The power-off and failure paths marked it idle. Thus a future SICD
provider must restore explicit ownership. It must not infer that every
unregistered peripheral is idle. WLAN L1 is not the same as controller
power-off. Its SICD support needs a separate source and device check.

A private ACPM queue diagnostic now builds for ARM. Fourteen actual
snapshot cases pass with ASan and UBSan. It reads indices and outstanding
slots through the current owner, with three bounded attempts. It exposes
no address or payload. It sends no command. It is not published or
installed. Its snapshots are independent per channel. A stable quiet
snapshot does not exclude a later transfer and is not an entry guard.


## Published firmware diagnostics

Source commit e1d392d packages the read-only ACPM residency and queue
readers in kernel release 24. The firmware format has 39 cases and 50000
bounds cases. The queue reader has 14 actual cases. The ARM object builds.
The public patch matches all four checked source files. The reader stays
off by default. It sends no IPC and adds no SICD entry or reset.

Modem release 18 and AoC release 4 download and pass signature checks.
The signed kernel 23 boot image is ready. No new RPM or boot image is
installed during the current thirty-minute CPD power test.


## Thirty-minute CPD power result and target

The USB-free RTC test passes. The cycle is 1800.140 seconds. Timekeeping
stays suspended for 1798.554 seconds. The charge counter drops by 60000
microampere-hours. Mean voltage is 4.0693 V. Average current is 119.99 mA
and average power is 488.28 mW. Temperature changes from 27.1 to 25.3 C.
The target is 20 to 50 mA. This result does not meet that target.

Cluster 1 completes 50 power-downs and 1799.044 seconds. Cluster 2
completes 48 and 1798.874 seconds. Hardware, rollback, and notifier errors
stay at zero. The ARM timer rate is 0.738 interrupts per second. All five
local domains restore context and return to off. The RTC alarm clears,
Wi-Fi returns, and the boot ID stays the same.

All SoC mode, MIF sleep, and SLC sleep counters remain zero. The AoC MIF
request has one assertion and no release. The completed CPD sample is
close to the earlier 119.93 mA WLAN L1 sample. This is not a matched CPD
A/B pair, so it does not prove a zero CPD contribution. It gives no clear
power saving. The main next target is the missing system-idle and MIF
path. Do not assign an unmeasured power value to AoC or another block.

The existing SIT owner records screen-state response status 22 before
and after sleep. A signal-strength indication appears after resume in
the saved metadata. Its timestamp is unavailable. It is not a proven
cause of the CP wake IRQ. The new bounded receive trace still needs a
normal reboot before it can run. The manager authorization fix is not
yet loaded. No cellular data or speed test is used.


## Signed kernel 24 RTC check

The signed kernel 24 RAM image passes the two-minute RTC test. The cycle
lasts 119.747 seconds. Timekeeping is suspended for 117.631 seconds.
The same-boot alarm wake passes. The alarm clears and Wi-Fi returns.
ModemManager authorization works before sleep and after resume. The
loaded modem 18 and AoC 4 build notes match their signed RPMs.
CPU 7 hotplug, front and main camera capture, all five domain restoration
checks, and protection services pass. USB is connected. This test does
not measure battery power. The normal boot flash remains pending.

CORE_STATS, SOC_STATS, and FLEXPMU_DBG read successfully. IPC_STATS
returns EINVAL before and after sleep. Its result is invalid. A separate
format correction preserves individual channel errors and later valid
channels. It passes 15 local cases and an ARM object build. Its device
test remains. No failed channel is treated as idle.

The existing modem owner still reports screen-state status 22. No wake
receive trace record is captured in this RTC cycle. This does not resolve
the earlier CP wake or identify its cause. The suspend target remains
20 to 50 mA. The latest complete power result remains 119.99 mA.


## Persistent signed kernel 24 checkpoint

The normal boot_a image uses the tested signed kernel 24 and this
builder's ramdisk. Normal startup, installed kernel, boot slot, default-off
diagnostics, modem registration, and protection checks pass. All five
unused domains are off. The standard runtime kernel guard is restored.
No userdata or vendor partition is changed. The suspend target remains
20 to 50 mA. This normal boot check does not measure battery power.

The public IPC format correction is source commit 77ff369. COPR build
11634284 will produce kernel release 25. It changes only the default-off
IPC diagnostic error report. Fifteen local cases, ARM compilation, and
patch replay pass. Its device test remains. Keep signed kernel 24 as the
current tested checkpoint until the next candidate passes.


## Normal boot wake and clock audit

Signed kernel 24 passes a 30.131-second RTC cycle after the boot_a flash.
Timekeeping is suspended for 28.448 seconds. The alarm clears. Wi-Fi,
modem registration, the five unused domains, and protection services pass.
ModemManager logging returns to INFO. No failed unit remains. USB is
connected. This is a functional check, not a battery power measurement.

The awake clock audit reads 701 clocks. Of these, 265 report hardware
enabled with an enable count of zero. This includes clocks without a
disable operation. The count does not prove that all 265 can be disabled.
The active command line contains three clk_ignore_unused flags and two
regulator_ignore_unused flags. All seven bound GS101 CMU devices have a
sysreg property. No CMU sysreg lookup error is logged. Native clock code
already programs DRCG for these providers. Do not duplicate its writes.

The clock framework reports a cached MIF rate of 2.028 GHz. A fresh
request through the existing ACPM owner returns 421 MHz on kernel 25.
The private module stays disabled. No frequency is written. Its
parameters show zero apply and restore counts. The module is removed
before the two-minute RTC check. Only the GPU has a devfreq device.
Pinned stock GS101 source a9b5edb4a1af922091683feff8f7804ec6986aea,
dts/gs101.dtsi, sets MIF suspend and minimum rates to 421 MHz. Its reboot
rate is 1.014 GHz. These are source values, not measured power savings.
A private, default-off module is prepared to test those rates through the
existing ACPM clock owner during suspend_late. It restores the saved rate
in resume_early or after a failed request. Nine failure and recovery cases
and ARM64 module compilation pass. The fresh 421 MHz reply removes the
reason for this rate-change test. It does not measure the memory rate
during sleep. No memory frequency policy is added to the normal image.

The exact stock modem conversion function confirms status 22 maps to
RIL status 6, REQUEST_NOT_SUPPORTED. The table identity prefix passes
all 18 checks. The screen-state request layout matches the stock builder.
The unsupported request is separate from the unresolved CP wake cause.
No packet format or firmware command is changed.

COPR build 11634284 succeeds. Kernel 25 RPM signatures, all 10975 exported
symbol versions, all 3065 DT properties, boot header, AVB hash, and our
ramdisk check pass. The checked diagnostic RAM image also sets
rd.pixel6a.ram=1. Its device checks pass below. The flashed checkpoint stays at
kernel 24. The latest complete USB-free result remains 119.99 mA and
488.28 mW. The target remains 20 to 50 mA.

## Kernel 25 RAM and TPU checks

Kernel 25 passes thirty-second and two-minute RTC wake tests. The cycles
last 30.028 and 119.967 seconds. Timekeeping is suspended for 23.653 and
113.452 seconds. Both alarms clear. Wi-Fi and modem registration return.
All five existing unused domains restore context and return to off.
CPU 7 hotplug and native front/main camera capture pass after wake.
The modem trace records no receive event in these RTC cycles. This does
not explain the earlier CP wake. USB is connected, so no battery power
value is assigned.

IPC_STATS format 2 reports six valid ring channels. The nine single-slot
channels report individual EINVAL errors. They are not treated as idle.
The reader does not stop before later valid channels. A quiet snapshot
is not a SICD entry guard. Stock is_acpm_ipc_flushed checks channel 0.
A complete native entry path still needs exclusion of new transfers.

The temporary RAM guard was copied without executable permission. This
stopped RTC startup and left the system clock behind the RPM signatures.
The guard mode is corrected. RTC restores the clock, and the signature
checks pass. Existing display hardware passes its completion checks.
The temporary unit override is removed. No normal image setting changes
for this test repair. The standard guard remains available for recovery.

The private TPU provider uses the complete public GS101 table. It saves
36 registers and checks PLL lock in the stock order. Six controlled power
cycles pass. Both cameras capture three buffers with TPU off. Thirty-second
and two-minute RTC repeats pass with all six domains off. Each domain
restores context and returns to off after wake. The two-minute cycle lasts
119.769 seconds, with 113.456 seconds of timekeeping suspension. The test
restores TPU to on before it exits. No TPU power saving is measured.

COPR commit fd4a83d adds power 6 and runtime 55. Power callbacks pass all
local failure and restoration checks. All six ARM64 modules build with
W=1. The text sections for the previous five modules are unchanged.
Runtime passes 25 startup and rollback tests. COPR builds 11634432 and
11634433 succeed. RPM signature checks pass on the host and the phone.
Signed kernel 25, power 6, and runtime 55 are installed. The standard
kernel check is restored. The tested normal image is flashed to boot_a.
Normal startup passes. All six loaded module build notes match the signed
RPM. All six domains are off. WLAN-only L1, modem registration, and
protection services are active. Both native cameras capture three buffers
after the normal RTC wake.
The builder now requires runtime 55 for TPU startup. The latest valid
USB-free result remains 119.99 mA / 488.28 mW. The target is 20 to 50 mA.

The private ACPM transfer guard passes 400000 concurrent test attempts.
Its wrapper clears the active count after success and six error results.
ASan and UBSan checks pass. The ARM64 object builds with W=1. The existing
inner transfer function is unchanged. No SICD entry caller is added.
This is a local source check, not a device test or a power saving. Queue
validation, hardware readiness, entry rollback, and first-exit release
still need the complete system-idle path.

The normal thirty-second RTC cycle lasts 30.474 seconds. Timekeeping is
suspended for 28.842 seconds. The alarm clears. Wi-Fi returns, and each
domain restores context and returns to off. No systemd unit fails. The
diagnostic flags are off, and the temporary RAM unit override is absent.
USB is connected. This test does not measure battery power.

The earlier RAM session had a black screen while SSH stayed available.
Its display setup had failed before Phosh started. The later setup
completion did not prove that the existing desktop recovered. The normal
boot starts the display successfully. Phosh reports an active screen.
Physical display confirmation and a USB-free power test remain.
If SSH works but the Power key does not respond, reboot through SSH and
hold Volume Down during restart to enter Fastboot.
