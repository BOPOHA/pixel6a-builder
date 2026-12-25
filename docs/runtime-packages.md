# Pixel 6a runtime packages

The builder owns image settings. COPR owns driver modules and hardware
startup. DNF installs the runtime packages and their driver dependencies.
The image build does not use the private Python exporter or old modules.

| Package | Function |
| --- | --- |
| `pixel6a-boot-support >= 1-6` | Initramfs USB networking, SSH diagnostics, and userdata root checks. |
| `pixel6a-runtime >= 1-6` | Battery, charge control, CPU protection, audio, radios, native display, GPU, camera GPIO, media keys, and display wake. |
| `pixel6a-runtime-modules >= 1-2` | Seven source-built helper modules, checked Device Tree sources, and the GPU shader check. |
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
ABI. New package names do not include `kernel51`. Existing driver names
remain until their sources change. COPR builds each package from public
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
`PARTLABEL=super`. The reader opens super read-only and uses the current
boot slot. It verifies geometry, headers, tables, and extent bounds.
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
files, MFC size, alias symlinks, and repeated startup. Live super inspection
and first-boot ordering tests are pending. The stock vendor image must
supply all nine files. Unsupported snapshot layouts and non-ext vendor
filesystems fail extraction.

Audio reads factory calibration from `persist` with `ro,noload`. It
requires both calibration checks and protection firmware before speaker
output. AOC loads once per boot. Charge control keeps charging inhibited
when battery data are missing or invalid. CPU protection uses checked
thermal readings and frequency limits.

First-use password setup belongs to the builder. It keeps the fixed
`pixel6a` account. The dialog runs as UID 1000. A fixed system service
sets only that account's first password. It retains an existing password.
Passwords pass through memory and a pipe. They are not written to logs
or temporary files. The root-owned completion file prevents another
prompt. Cancel keeps the account locked and permits a retry on reboot.
Automatic login and debug lock settings stay as before.

Signed runtime release 1-6 comes from [COPR build 11593641](https://copr.fedorainfracloud.org/coprs/build/11593641/).
The RPM is available in the Fedora 45 aarch64 repository.
MFC and GStreamer come from builds 11591463 and 11591464.

See [driver checks](driver-support.md) for device results and open tests.
