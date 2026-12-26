# Pixel 6a runtime packages

Current versions are `7.3.0` for the kernel and external drivers,
and `1.0-1.fc45` for runtime packages. The exact kernel ABI is
`7.3.0-pixel6a.fc45.aarch64`. Historical release numbers below record
earlier phone tests. They do not describe tests of the new RPMs.

The builder owns image settings. COPR owns driver modules and hardware
startup. DNF installs the runtime packages and their driver dependencies.
The image build does not use the private Python exporter or old modules.

| Package | Function |
| --- | --- |
| `pixel6a-boot-support >= 1.0-1` | Initramfs USB networking, SSH diagnostics, and userdata root checks. |
| `pixel6a-runtime >= 1.0-1` | Protected hardware startup, desktop helpers, and boot slot confirmation. |
| `pixel6a-runtime-modules >= 1.0-1` | Seven source-built helper modules, checked Device Tree sources, and the GPU shader check. |
| `pixel6a-mfc` | GS101 H.264 decoder and startup service. |
| `pixel6a-gstreamer-v4l2` | GStreamer 1.28.10 seek fix for Video Player. |
| `pixel6a-phosh-gdk` | Phosh GDK settings for the tested kernel and GTK version. |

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

`greetd` waits for hardware startup. The session runs as `pixel6a`, UID
1000. It selects GLES2 and private Mesa only after the GPU check passes.
Otherwise, it selects Pixman. Settings uses the Cairo GTK renderer.
Launchers identify mobile apps so the Phosh filter does not hide them.

Video Player uses the private V4L2 plugin only while the Fedora GStreamer
version is 1.28.10. It keeps a separate plugin registry. Other apps use
their normal plugin paths. Rebuild the plugin before enabling this fix
with a different GStreamer version.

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
The RPM also blocks automatic loading of firmware-dependent modules.
The builder omits those modules from the initramfs. The audio, Wi-Fi,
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
