# Pixel 6a driver checks

## Current image test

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
| Bluetooth | Startup passed. The controller is powered. | Earlier mouse input passed. Headset sound and coexistence tests remain open. |
| Audio | Both factory calibration checks passed. Speaker controls are 1000, gain 17, and digital volume 817. PipeWire starts muted. | Earlier speaker playback and volume key tests passed. Microphone and Bluetooth audio need physical tests. |
| Video | The decoder node starts. GStreamer selects the private V4L2 plugin. The packaged Video Player launcher passes its checks and runs `--help`. | Earlier generated H.264 decoding and seeks passed. Test a longer clip. |
| NFC | Runtime startup remains included. | Earlier controller registration passed. Tag detection remains open. |
| Settings | The desktop package remains installed. | Earlier Settings tests passed. Repeat the remaining panels. |

## New driver preparation tests

Five signed test RPMs were installed separately on the phone.
The builder does not include them in userdata. They have no startup
services. Each stage used a separate 180-second recovery timer.
SSH, Phosh, and the protection services passed after each completed stage.
All manual test modules were unloaded after the tests.
The user then requested another camera module load. Both camera test
modules loaded again. The PMIC outputs returned to off. Phosh and the
protection services stayed active. This did not enable camera capture.

| Package | Version and release | Device result | Remaining function |
| --- | --- | --- | --- |
| `pixel6a-rtc` | `7.3.0-1.fc45` | Snapshots are valid. The stock read latch gives advancing seconds. A read without the latch returns a stale sample. | RTC class, boot time, time setting, alarms, and backup power. |
| `pixel6a-camera` | `7.3.0-1.fc45` | The stock PMIC sequence passed. The matrix reads zero. Outputs return to zero and direction mask 63. CIS clocks read 24.576 MHz. Requests for 24 MHz and 19.2 MHz both round to 12.288 MHz. | Correct sensor clocks, supplies, CSI, ISP, and capture. |
| `pixel6a-vibration` | `7.3.0-2.fc45` | Release 1 blocked on an I2C lock. Release 2 fixes that error. Both repeated probes stop with `EOPNOTSUPP` at the GPIO direction check. No reset or amplifier output started. | Native GPIO direction reads, identification, firmware, protected output, and force feedback. |
| `pixel6a-gnss` | `7.3.0-1.fc45` | The SPI5 test node loads and unloads. GPIO preflight stops with `EOPNOTSUPP`. Handshake and SSI receive were skipped. | Native GPIO direction reads, handshake, transport, GNSS class, firmware, and satellite fix. |
| `pixel6a-modem` | `7.3.0-1.fc45` | The synthetic SIT codec passes. Controller, CP interface, and endpoint are absent. No link or modem was started. | Controller node, authenticated boot, mailbox, DMA, WWAN, calls, and data. |

The corrected vibration RPM was built in
[COPR build 11598624](https://copr.fedorainfracloud.org/coprs/build/11598624).
Its signature passed on the host and phone. The code gets an adapter
reference after the I2C scan releases its lock. The recovery timer
restarted the phone after the first blocked probe. Shutdown needed extra
time because that probe was blocked in the kernel.

The native Samsung GPIO driver has input and output direction handlers.
It has no direction-read handler. Keep the preparation driver checks.
Add the missing kernel interface before repeating vibration and GNSS.

The stable kernel has RTC class, GNSS class, WWAN, and memoryless force
feedback support disabled. The RTC preparation module does not set boot
time. After recovery, the system clock returned to the image build time.
RPM rejected the newer signature until the system clock was set from the
host. The signature then passed. No signature check was bypassed.
Native interfaces need a separate kernel build and device tests.

These preparation results do not prove camera capture, vibration output,
satellite reception, or modem operation. No automatic startup was added
for the five test packages.

## Suspend tests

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

None of the five preparation drivers needs only human validation.
RTC needs its class interface. Camera needs correct clocks and capture
support. Vibration and GNSS need GPIO direction reads and later native
interfaces. Modem needs controller nodes and its boot and data paths.

NFC tag detection, microphone input, and Bluetooth headset audio are
available paths for physical tests. No new code change is selected for
these tests yet. A failed test can still require a fix.
For NFC, use a known tag. For microphone input, record and play speech.
For Bluetooth audio, pair a headset and check playback and microphone input.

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
