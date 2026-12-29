# Pixel 6a runtime packages

Current versions are `7.3.0` for the kernel and external drivers,
`1.0-2.fc45` for boot support, and `1.0-33.fc45` for runtime. Runtime modules use
`1.0-2.fc45`. Kernel release 16 is required for the tested GS101 UFS
sleep sequence. The exact kernel ABI is
`7.3.0-pixel6a.fc45.aarch64`. Historical release numbers below record
earlier phone tests. They do not describe tests of the new RPMs.

The builder owns image settings. COPR owns driver modules, hardware
settings, and startup. DNF installs the runtime and its dependencies.
The image build does not use the private Python exporter or old modules.

| Package | Function |
| --- | --- |
| `pixel6a-boot-support >= 1.0-2` | Initramfs USB networking, SSH diagnostics, root checks, and firmware loading rules. |
| `pixel6a-runtime >= 1.0-33` | Hardware settings, protected startup, desktop helpers, boot slot confirmation, GNSS checks, RTC, modem startup, and call audio routes. |
| `pixel6a-aoc >= 7.3.0-3` | AOC services and the native modem receive-volume control. |
| `pixel6a-amplifiers >= 7.3.0-2` | Protected speaker drivers and native modem call endpoints on the AOC card. |
| `pixel6a-modem >= 7.3.0-17` | S5123 kernel ports, stock input reader, and firmware boot client. |
| `pixel6a-modem-daemon >= 0.1.0-3` | RFS, GEMS temperature responses, radio extension, and GIPC file services. |
| `pixel6a-modem-tools` and `libsamsung-sit >= 0.1.0-3` | SIT ModemManager and the tested SIM decoder. |
| `pixel6a-rtc >= 7.3.0-3` | S2MPG10 time reads and checked UTC writes. Runtime sets boot time and synchronizes the RTC after NTP. Alarms remain unsupported. |
| `pixel6a-vibration >= 7.3.0-9` | Bounded CS40L26 force feedback. Runtime owns firmware extraction, startup, and input permissions. |
| `pixel6a-gnss >= 7.3.0-6` | GPIO and supply control, MCU wake, and one bounded SSI header check. Firmware startup and satellite reception remain open. |
| `pixel6a-camera >= 7.3.0-3` | Manual sensor clock checks and the bounded camera PMIC test. Capture remains unsupported. |
| `neard-tools` | The `nfctool` command for NFC controller tests. |
| `pixel6a-runtime-modules >= 1.0-2` | Seven source-built helper modules, checked Device Tree sources, and the GPU shader check. |
| `pixel6a-mfc` | GS101 H.264 decoder and startup service. |
| `pixel6a-gstreamer-v4l2 >= 1.28.10-3` | Video Player launcher and GStreamer 1.28.10 seek fix. |
| `pixel6a-phosh-gdk >= 3.24.52-5` | Phosh GDK settings for the tested kernel and GTK version. |

Runtime `1.0-33` requires kernel `7.3.0-16`, modem `7.3.0-17`,
Wi-Fi `7.3.0-9`, and modem daemon `0.1.0-3` or later. These RPMs correct
the GS101 UFS sleep sequence, balance PHY initialization, complete the
modem quiet wait, and reply to GEMS temperature requests. Runtime keeps
the quick SIT modem sleep path. It freezes the CPU guard cgroup during
sleep and selects `s2idle_keep_d0=Y` in the existing Wi-Fi startup script.

The kernel ABI stays unchanged. Three watched long cycles passed: 85.5,
301.2, and 307.7 seconds between kernel entry and exit. No early modem
wake, Wi-Fi trap, command timeout, UFS, PHY, PCI power, or kernel fault
occurred. The CPU guard did not restart. Both SSH paths, association,
registration, and small LAN gateway tests passed. Sleep power use remains
unmeasured. Keep automatic suspend disabled.
Signed COPR runtime build 11607007 passed all 58 package tests. Installation,
RPM verification, and normal reboot passed. The startup service selected
D0 `Y` without a manual write. Wi-Fi, both SSH paths, modem registration,
Phosh, and protection services passed. No system service failed.
The Wi-Fi driver applies and restores firmware sleep settings through Linux.
The display wake helper waits for the user session to thaw.
The runtime updates the existing `/usr/lib/clock-epoch` timestamp after a verified
runtime upgrade. This prevents an immediate reboot from using a clock
value older than the new RPM signature. It does not replace RTC or NTP.

## Charge policy update

Runtime release 33 checks battery presence, health, voltage, capacity, and
temperature on each timer run. Missing, unreadable, or invalid readings
select charge inhibit. A control write or readback failure requests inhibit
and reports failure. The helper serializes manual and timer controls.

Charging stops at 80 percent and restarts at 78 percent. At 79 percent,
the selected state is kept. The existing 10 through less than 40 C and
3.0 through 4.45 V limits remain in use. Fourteen regression tests pass.
Signed COPR build [11609055](https://copr.fedorainfracloud.org/coprs/build/11609055)
passed all 79 runtime tests. Host and phone signatures passed. Physical
charge current, USB removal, and threshold tests remain open.

## RTC and GNSS update

Runtime release 31 reads RTC before `time-set.target` and `sysinit.target`.
It moves system time forward only. The RTC write option is enabled by the
RPM startup service. A timer writes hardware UTC only after NTP reports
synchronization. The signed RTC release 3 and runtime release 31 passed
installation and normal reboot. Runtime release 32 also requires GNSS
release 6 for both SSI header length checks. Its signed RPM passed all
65 package tests. Runtime 32 and GNSS 6 passed installation and normal
reboot. Both SSH paths and all checked hardware services remained active.

Userdata now includes the manual camera test package and `neard-tools`.
These packages supply test commands. They do not enable camera capture
or run NFC polling at startup. The image build still needs no local
firmware files. See the [unattended review](unattended-driver-review.md).

## Configuration ownership

Runtime `1.0-20` owns the ALSA profiles, WirePlumber rules, audio defaults,
Wi-Fi interface names, display and touch module settings, ALSA restore
masks, and the greetd hardware ordering settings. Defaults are installed
under `/usr/lib/` and `/usr/share/`. ALSA masks are installed under `/etc/`
before hardware startup. Audio startup checks these masks.

Runtime `1.0-20` also owns `/etc/phoc/phoc.ini` and
`/etc/dconf/db/local.d/50-pixel6a-hardware`. Display dimensions and
scale are unchanged. The dconf file enables the tested manual Suspend
button. Both files preserve user changes during RPM upgrades. RPM
installation and removal update dconf. Fedora supplies the profile
`/etc/dconf/profile/user`, which already reads the local database.
The builder keeps screen lock, idle suspend, and application settings
in `system-config/etc/dconf/db/local.d/51-pixel6a`. It updates dconf
after copying those image preferences.

COPR build [11602438](https://copr.fedorainfracloud.org/coprs/build/11602438)
published runtime `1.0-20` from commit `baebac4`. Its signature and payload
checks passed with the project signing key. The local RPM build passed
all 58 runtime tests. RPM upgrade checks preserved unchanged and changed
display files. All seven dconf defaults kept their previous values.
The clean image build and slot `a` flash passed on 27 December 2026.
Automatic startup passed. The user confirmed Phosh, battery percentage,
Settings, and Wi-Fi networks. See the [current checkpoint](driver-support.md#current-image-test)
and [fix order](driver-support.md#fix-order).

The runtime requires boot support `1.0-2`, the H.264 decoder, Phosh GDK,
and the audio stack. Its preset includes the decoder. The builder gets the
installed Pixel 6a unit names and applies their RPM presets with
`systemctl --root=... preset UNIT...`. It enables greetd, NetworkManager,
SSH, ModemManager, and the system clock service as image choices.

Boot support generates the root modprobe blacklist and the initramfs
driver exclusions from one `firmware-modules.conf` source. Both stages
block firmware-dependent drivers until the root firmware service runs.
Boot support also selects the UFS drivers. The builder dracut configuration
contains generic initramfs settings.

The builder keeps user creation, automatic login, desktop preferences,
SELinux first-boot settings, image size, and boot image parameters.
The runtime reads the account from `/etc/pixel6a/session.conf`. The default
is user `pixel6a`, UID 1000. The builder reads this file before user creation
and generates greetd automatic login from `userdata/greetd.toml.in`.
The image root marker is still required.

Publish boot support `1.0-2`, runtime `1.0-28`, Phosh GDK `3.24.52-5`, and
GStreamer `1.28.10-3` in COPR before building these images.
Then run `make -B boot userdata` to replace existing boot and userdata
images. The UFS driver is also in initramfs. Vendor boot needs no rebuild
for these changes. The minimum versions prevent a build with missing hardware settings. Use
kernel release 12 or later and modem release 13 or later.
Runtime release 4 passed COPR build
[11600767](https://copr.fedorainfracloud.org/coprs/build/11600767).
Its signed RPM passed installation and the normal reboot test on the phone.

Runtime release 4 enables `pixel6a-gnss-check.service`. The service checks
the running kernel build ID before GPIO access. It checks MCU wake and one
SSI header at boot. It then restores the GPIO and supply state and removes
both test modules. It reports only status and byte counts. It does not load
firmware, hold GNSS power on, or provide a satellite fix. Kernel release 4
or later is required. The builder keeps this startup policy in the RPM.

Runtime release 5 enables `pixel6a-rtc-setup.service`. The service checks
the running kernel build ID before loading RTC. It requires valid advancing
samples and checks read-only ioctls against sysfs. The module stays loaded
so `/dev/rtc0` remains available. It does not set the system clock, hardware
time, or alarms. Automatic clock reads and writes remain disabled in the
kernel. The builder gets this startup policy through the runtime RPM.

A fresh userdata build removes the old builder hardware overrides. For an
RPM upgrade of an existing image, first check the old `/etc/` modprobe,
modules-load, Wi-Fi link, WirePlumber, and greetd files. Remove old builder
copies only if they contain no user changes. These files can override the
new RPM defaults. Keep the packaged ALSA masks.

## Modem startup

Runtime release 11 requires modem release 10 for the native packet queues.
LTE DNS and HTTPS, SMS sending, and SMS reception pass on the phone.
The user confirmed call speech in both directions on 27 December 2026.
The user confirmed sufficient speaker and earpiece call volume at
100 percent. Saved volume restoration passed after normal reboot.
IMS qualification remains open.

Runtime release 16 supplies the standard `Voice Call` ALSA UCM profile.
Amplifier release 2 adds AOC EP5 playback and EP4 capture. The profile selects the earpiece
or speakers. It keeps factory calibration and amplifier protection active.
The desktop call service waits for the call audio nodes. It starts the first call
unmuted at 35 percent volume and prepares native PCM 4 and PCM 5. PCM 4 starts
modem audio. The service maps desktop volume and mute to the call controls.
The Calls speaker button changes the protected amplifier route while
the call profile stays active. The service stops when HiFi returns. It records no audio.
AOC release 3 adds the native receive-volume control. Runtime release 16
preserves media settings during calls and restores them after HiFi returns.
The user confirmed speech in both directions with the new endpoints.
Driver control tests pass for volume, output mute, microphone mute, and
speaker selection. Both speaker amplifiers use stock gain 17. The earpiece
uses stock gain 6. Call end closes the native PCM handles cleanly.
The native output stayed at 35 percent during the initial volume test,
although the user selected 100 percent. At 100 percent, the user confirmed
sufficient speaker and earpiece call volume and working slider control. Runtime release
19 saves the selected volume in the desktop account and restores it for
later calls. It stores one volume value, with no call history or audio.
The modem was already at its maximum volume setting. Saved volume
restoration passed after normal reboot.

Runtime release 11 owns the modem setup service, file service, boot service,
udev rules, and SIT ModemManager override. The file ports must be open before
the CP boots. The boot client reports readiness after successful firmware
and SIT checks. It keeps the boot port open and releases the SIT port.

The phone reads stock modem inputs and `vendor` without writes. It caches
carrier files under `/var/lib/pixel6a/modem/stock`. Private NV changes stay
under `/var/lib/pixel6a/modem/state`. Fresh boot inputs use
`/run/pixel6a-modem`. RFS serves saved NV files. Firmware boot uses the full
checked stock input. No firmware or device identity is in Git or COPR.

SIM identity reads, carrier selection, and roaming registration passed.
The image creates no mobile data profile. Configure the current carrier APN
and authentication for your SIM. LTE DNS and HTTPS, SMS sending, and SMS
reception pass with the tested phone profile. The call speech result is
recorded above. IMS qualification remains open.
The test profile uses manual connection and metered data.

## Incoming call alerts

Runtime release 17 requires `libcanberra-backend-pulse`, `feedbackd`, and
`sound-theme-freedesktop`. The image disables weak dependencies. The missing
PulseAudio backend caused libcanberra to report `No such driver` and the
phone did not ring. The user heard the standard ringtone after installing
the backend. The user confirmed ringtone and vibration on a real incoming call.

First-use defaults enable the protected speaker at 35 percent and the
ringtone role at full volume. The runtime checks protection firmware and
calibration before enabling output. Saved user mute settings remain in effect.

Runtime release 18 requires vibration release 9. It owns retained firmware
extraction, the startup service, input permissions, and the device feedback
theme. The driver RPM has no runtime dependency. The service checks the
running kernel and starts after SSH, CPU protection, and protected audio.
It sends no effect during startup. The input rule gives the active desktop
account access to the motor. Incoming call feedback uses a 100 ms rumble
pulse. The driver keeps its tested ten percent gain limit.

Vibration startup, input permissions, feedback invocation, idle state, and
phone health passed. The user confirmed physical vibration during an
incoming call. Automatic startup and feedback invocation passed after
normal reboot. Full output gain and vibration suspend still need tests.

Signed COPR builds
[11602344](https://copr.fedorainfracloud.org/coprs/build/11602344) for runtime
`1.0-19` and
[11602329](https://copr.fedorainfracloud.org/coprs/build/11602329) for vibration
`7.3.0-9` passed. Both RPMs were installed over USB with signature checks.
Package verification passed after normal reboot. Phosh, ModemManager,
speaker protection, and vibration startup were active. All 69 AOC services
were present. No system services failed. Native call controls restored
100 percent volume, selected both routes, and closed the PCM handles.
Incoming feedback completed and the motor returned to its idle state.

## Session and media settings

To select another account before an image build, add
`system-config/etc/pixel6a/session.conf` with these settings:

```ini
[Session]
User=owner
UID=1234
```

The UID must be from 1000 to 65535. Runtime helpers use this account for
the user bus, PipeWire, media keys, display wake, and boot confirmation.
Display wake changes to the configured account before its Python helper
starts. Audio restoration and media keys keep root access for protected
hardware and saved state. Do not change this file alone on an installed
image. The account, home directory, and greetd settings must also match.

`pixel6a-gstreamer-v4l2` owns `showtime-launch.sh`. The builder supplies
the app launchers. The RPM requires GStreamer 1.28.10 and uses a separate
plugin registry. Phosh GDK requires GTK `3.24.52-7.fc45` and the matching
kernel. Both launchers stop with a clear message on a mismatch or a
missing private library. A new library version needs a checked RPM update.

`audio-defaults.json` is the source for speaker control values. The RPM
generates the UCM profile from `HiFi.conf.in`. Audio restoration reads the
same values. Playback volume stays at 1000, amplifier gain at 17, and
digital volume at 817. Calibration and protection checks remain active.

## Local review

Local checks passed on 26 December 2026:

- The expanded RPM install sections and package checks passed in test roots.
- All installed files are covered by the RPM file lists. No package or builder file conflicts remain.
- All 42 session, audio, firmware, boot-record, and launcher tests passed.
- The builder preset step enabled 20 units, including the H.264 decoder. ALSA restore stayed masked.
- The Phosh suspend service kept its vendor startup link.
- The explicit systemd ordering graph has 65 edges and no cycles. Firmware extraction still precedes udev and module loading.
- The generated UCM profile matches the previous profile exactly.
- The account change works with `NoNewPrivileges` in a mapped user namespace.
- Shell and RPM syntax and patch whitespace passed.

COPR builds and phone tests remain. The library install checks used test
files. They did not compile GTK or GStreamer. Publish the four versions
listed above before image tests. The external drivers need no rebuild.

## Earlier device results

Runtime release 1-3 ignores blank lines when it compares the generated
display and GPU Device Tree sources. It keeps all hardware value checks.
It also sets the tested amplifier volume after protection and calibration
checks. Module release 1-2 aligns each Device Tree array to eight bytes.
The kernel rejects an unaligned array. Release 1-4 makes the desktop slider
and physical volume keys use the default output volume. Media role paths
stay at full volume. The initial output is 35% with mute. Release 1-5 uses
stock Bluejay amplifier gain 17 and selects the protected DSP path. The
older gain 0 setting reduced the maximum sound level. The stock setting
comes from [Google Bluejay mixer paths](https://android.googlesource.com/device/google/bluejay/+/refs/heads/main/audio/bluejay/config/mixer_paths.xml).

The runtime requires the existing signed driver RPMs and matching kernel
ABI. Package names use stable device and function names.
Renamed RPMs replace the previous package names during upgrades. COPR builds each package from public
source. No source RPM is built on the host.

`greetd` waits for hardware startup. The default session runs as `pixel6a`,
UID 1000. It selects GLES2 and private Mesa only after the GPU check passes.
Otherwise, it selects Pixman. Settings uses the Cairo GTK renderer.
Launchers identify mobile apps so the Phosh filter does not hide them.

Video Player requires the private V4L2 plugin and Fedora GStreamer 1.28.10.
It keeps a separate plugin registry. Other apps use their normal plugin
paths. Rebuild and check the plugin before using another GStreamer version.

The cloud image build needs no firmware files. Release 1-6 adds a root
filesystem service to extract them on the phone. It uses the checked
`read-stock-vendor.py` reader for the retained vendor image in
`PARTLABEL=super`. The reader opens super read-only and uses the supplied
Android boot slot. Release 1-7 handles a kernel without Android bootconfig.
If no slot is supplied, it selects checked retained `vendor_a`, then tries
`vendor_b`. An invalid supplied slot fails. It verifies geometry, headers,
tables, and extent bounds.
It supports primary and backup metadata. If the super symlink is absent,
`blkid` reads GPT directly. The service does not wait for udev discovery.

The service runs after the root remount. It runs before
`systemd-modules-load.service` and `systemd-udev-trigger.service`.
It has `DefaultDependencies=no`.
Boot support blocks automatic loading of firmware-dependent modules.
It also omits those modules from the initramfs. The audio, Wi-Fi,
Bluetooth, and MFC services require firmware extraction through unit
settings. They load their modules explicitly after extraction succeeds.
No module reload is used. AOC autoload remains disabled.

The temporary vendor image stays under `/run`. Its size limit is
2,000,000,000 bytes. It is removed on exit. `debugfs` reads the ext vendor
filesystem without mounting it. All nine regular files are checked before
installation. These are the output paths under `/usr/lib/firmware/`:

| Function | Files |
| --- | --- |
| AOC | `aoc.bin` |
| Speaker protection | `cs35l41-dsp1-spk-prot.wmfw`, `cs35l41-dsp1-spk-prot.bin`, `R-cs35l41-dsp1-spk-prot.bin` |
| Wi-Fi | `updates/brcm/brcmfmac4389c1-pcie.bin`, `updates/brcm/brcmfmac4389c1-pcie.txt`, `updates/brcm/brcmfmac4389c1-pcie.txt_ES21`, `updates/brcm/brcmfmac4389c1-pcie.clm_blob` |
| Bluetooth | `updates/brcm/BCM.hcd`, `updates/brcm/BCM4389C1.hcd`, `updates/brcm/BCM4389C1.google,gs101-bluejay.hcd` |
| Video decoder | `pixel6a-mfc/mfc_fw.bin` |

The ES21 Wi-Fi file and two extra Bluetooth names are relative symlinks.
Both speaker coefficient files come directly from stock vendor storage.
No speaker coefficient file is generated. The MFC firmware must contain
722016 bytes. Missing files leave no completion stamp and prevent the
four hardware services from starting. No proprietary firmware is included
in Git, COPR, or build inputs.

The completion stamp is `/usr/lib/firmware/.pixel6a-stock-ready`.
`ConditionPathExists=` skips extraction immediately on later boots.
Remove the stamp on the phone to repeat extraction if firmware files are
removed. A failed extraction leaves no stamp and retries on the next boot.

The local tests use synthetic AOSP metadata and synthetic firmware files.
They check both slots, backup metadata, checksums, extent bounds, missing
files, MFC size, alias symlinks, repeated startup, and absent bootconfig.
Live super inspection and extraction from `vendor_a` passed.
On 25 December 2026, a boot with the completion stamp removed passed.
Extraction finished at 5.98 seconds. Static module loading and udev
coldplug started after it finished. All runtime services passed.
The stock vendor image must supply all nine files.
Unsupported snapshot layouts and non-ext vendor
filesystems fail extraction.

Audio reads factory calibration from `persist` with `ro,noload`. It
requires both calibration checks and protection firmware before speaker
output. AOC loads once per boot. Charge control keeps charging inhibited
when battery data are missing or invalid. CPU protection uses checked
thermal readings and frequency limits.

The image creates the `pixel6a` account with UID 1000. Set its password
with `passwd pixel6a` from a root terminal. Use `passwd` in the user
terminal to change it later. The image supplies `cracklib-dicts` for
Fedora's password checks. The desktop uses automatic login.

Release 1-9 supplies `pixel6a-boot-success.service`. It runs after the
desktop and protected audio are ready. The helper requires the userdata
root, USB SSH, CPU protection, charge policy, and the Phosh user session.
It compares the active installed boot kernel with the running kernel
package. The unit waits for battery setup to finish. It does not require
the charge timer because battery setup stops that timer for a short time.
The helper still checks that the timer is active. A read-only status
check is available:

```sh
/usr/libexec/pixel6a/mark-boot-success.py check
```

The helper uses Google's checked Pixel DEVI layout. It accepts an
8192-byte partition with major version 3 and minor version 3 or later.
It requires one active, bootable slot. It sets only that slot's success
bit and verifies the full partition after `fsync`. If the partition was
read-only, it restores that state after the update or a failed write.
An already confirmed slot causes no write. Nine synthetic tests cover
both slots, invalid records, readback, and read-only state restoration.
On 25 December 2026, all three images were flashed to slot `a`.
The image contained signed runtime 1-9. First-boot extraction finished
at 5.97 seconds, before root filesystem module loading at 5.98 seconds.
Relabeling finished and the phone restarted. The service then confirmed
slot `a` automatically. The partition stayed read-only after confirmation.
All checked runtime services passed. No system or user units failed.
A normal reboot after flashing also passed. Slot `a` stayed confirmed.
The completion stamp skipped firmware extraction. All checked runtime
services passed again.

The earlier device tests used runtime release 1-9.
The release 1-9 RPM signature and payload digest passed local checks.
Release 1-9 installed-file checks passed on the phone.
Current builds are [runtime 11597955](https://copr.fedorainfracloud.org/coprs/build/11597955/),
[MFC 11597962](https://copr.fedorainfracloud.org/coprs/build/11597962/), and
[GStreamer 11597948](https://copr.fedorainfracloud.org/coprs/build/11597948/).
Old COPR builds are removed after the successful full rebuild.
The source and earlier release history remain in Git.

See [driver checks](driver-support.md) for device results and open tests.

The installed signed runtime 33 RPM passed verification and normal reboot.
Four automatic timer runs checked all five readings and selected charge
inhibit at 98 percent. Both SSH paths, Phosh, modem registration, and
protection services passed. No system service failed. Physical charge
current and USB removal tests remain open.
