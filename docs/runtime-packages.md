# Pixel 6a runtime packages

The builder owns image settings. COPR owns driver modules and hardware
startup. DNF installs the runtime packages and their driver dependencies.
The image build does not use the private Python exporter or old modules.

| Package | Function |
| --- | --- |
| `pixel6a-boot-support >= 1-6` | Initramfs USB networking, SSH diagnostics, and userdata root checks. |
| `pixel6a-runtime >= 1-5` | Battery, charge control, CPU protection, audio, radios, native display, GPU, camera GPIO, media keys, and display wake. |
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

Stock firmware stays in the ignored `firmware/` directory. The builder
copies it into `/usr/lib/firmware/`. Supply matching Bluejay stock files
with these paths relative to `firmware/`:

| Function | Files |
| --- | --- |
| AOC | `aoc.bin` |
| Speaker protection | `cs35l41-dsp1-spk-prot.wmfw`, `cs35l41-dsp1-spk-prot.bin`, `R-cs35l41-dsp1-spk-prot.bin` |
| Wi-Fi | `updates/brcm/brcmfmac4389c1-pcie.bin`, `updates/brcm/brcmfmac4389c1-pcie.txt`, `updates/brcm/brcmfmac4389c1-pcie.txt_ES21`, `updates/brcm/brcmfmac4389c1-pcie.clm_blob` |
| Bluetooth | `updates/brcm/BCM.hcd`, `updates/brcm/BCM4389C1.hcd`, `updates/brcm/BCM4389C1.google,gs101-bluejay.hcd` |
| Video decoder | `pixel6a-mfc/mfc_fw.bin` |

Use the stock Wi-Fi NVRAM file for both `.txt` names. Use the stock
Bluetooth firmware for all three Bluetooth names. Keep both original
speaker coefficient files. The MFC firmware must contain 722016 bytes.
No firmware is committed.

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

The signed runtime release 1-5 comes from [COPR build 11591514](https://copr.fedorainfracloud.org/coprs/build/11591514/).
MFC and GStreamer come from builds 11591463 and 11591464.

See [driver checks](driver-support.md) for device results and open tests.
