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
| Bluetooth | Startup passed. The controller is powered. | Earlier mouse input passed. On 27 December 2026, the user confirmed headset audio. Headset microphone input and coexistence tests remain open. |
| Audio | Both factory calibration checks passed. Speaker controls are 1000, gain 17, and digital volume 817. PipeWire starts muted. | Earlier speaker playback and volume key tests passed. On 27 December 2026, the user confirmed Bluetooth headset audio and browser microphone input through YouTube voice search. Bluetooth headset microphone input remains untested. |
| Video | The decoder node starts. GStreamer selects the private V4L2 plugin. The packaged Video Player launcher passes its checks and runs `--help`. | Earlier generated H.264 decoding and seeks passed. Test a longer clip. |
| NFC | Controller startup, initialization, and target detection passed. Six standalone scans passed after recovery. Two read-only ISO-DEP tests each read a 40-byte card directory response with status `9000`. | The earlier stalled state needs a confirmed cause. Repeat after tag removal. NDEF reading, payments, and card emulation remain untested. |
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
