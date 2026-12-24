# Pixel 6a runtime packages

The builder owns image settings. COPR owns hardware modules and runtime RPMs.
DNF must install each runtime RPM with its dependencies.
The build must not need the private Python exporter, `runtime.tar`,
or files from a running phone.

The current builder includes the 14 main COPR packages and all 37 Fedora
packages listed in `pixel6a-private/scripts/integration-manifest.py`.
It selects package names that are not already dependencies.
The full OpenH264 codec comes from `fedora-cisco-openh264`.
The image still uses Pixman because native startup is not yet packaged.
USB networking and root verification belong to `pixel6a-boot-support`.
Its source is now in `pixel6a-copr/drivers/pixel6a-boot-support/`.
The current build requires release 1-6 or later of this package.
COPR build `11591416` supplies release `1-6.fc45.noarch`.
The package supplies public key SSH to the initramfs for boot diagnostics.
It uses the USB interface name pattern required by Linux 7.3.
Root verification uses the final boot parameter and runs before the root filesystem check.

| Finding | Current image | Remaining RPM work |
| --- | --- | --- |
| User session | UID 1000, device groups, PAM, unlocked Phosh, Dconf defaults | Package native session environment after display and GPU startup pass. |
| Desktop apps | Fedora apps, Settings and Bluetooth launchers, Settings D-Bus service, file associations | Package the private Mesa environment for native app rendering. |
| Touch and keys | `fts_touch_spi` loads at startup | Package media keys and display wake helpers. |
| Audio | UCM profiles, WirePlumber settings, muted defaults, ALSA restore masks | Package audio setup, calibration checks, saved volume, and startup units. |
| CPU | `cpufreq_dt` stays blocked from automatic loading | Package the thermal node, CPU setup, limits, and guard. |
| Battery | Driver RPM is installed | Package gauge setup and the 80 percent charge policy timer. |
| Display and GPU | Driver RPMs and private Mesa are installed; startup enables the checked simpledrm frame trigger from the kernel RPM | Package native node modules, startup, and monitoring. |
| Wi-Fi and Bluetooth | Driver RPMs, BlueZ, NetworkManager, and interface names are installed | Package firmware setup, module loading, and controller startup. |
| NFC | Driver RPM is installed; startup is disabled | Correct the unit dependencies and package its complete startup checks. |
| Camera | GPIO driver and Fedora camera tools are installed | Package GPIO startup. Camera capture is not implemented. |
| Clock | Systemd uses the build time as its clock epoch; Chrony is enabled | Check clock correction on the phone. |
| Storage and USB | The builder requires `pixel6a-boot-support >= 1-6`; USB SSH and the userdata root mount pass on the phone | Test a second boot. |
| Video | Fedora players and codecs are installed | Add MFC and GStreamer V4L2 package sources, MFC startup, and the Showtime launcher. |
| Firmware | Fedora `linux-firmware` is installed | Supply the missing device firmware through a separate local package. |

The phone test confirms that Fedora mounts userdata and starts Phosh.
No system units failed. The display frame counter advanced from 3 to 10
after `pixel6a_display_handoff enable=1` enabled the frame trigger.
The user confirmed physical screen output. The two startup settings are
also installed on the phone. Automatic loading on a second boot still
needs a test.

The static audio and interface settings come from the private notebook's
`device/config/` and `device/ucm2/Pixel6a-AOC/` files. They contain no device
credentials or calibration records. The Settings launchers use Fedora
commands directly. They do not need `desktop-app.sh`.
The image uses standard application files for Software, Files, and mpv.

Use these steps to finish the COPR packages:

1. Add the missing native module sources to their device packages.
   The private bundle contains `pixel6a_gsa_node.ko`,
   `pixel6a_speaker_dsp.ko`, `pixel6a_thermal_node.ko`,
   `pixel6a-bt-baud-probe.ko`, `display-dsi-node.ko`,
   `display-dsi-read.ko`, and `gpu-node.ko`.
   Build them from reviewed source against the exact kernel development RPM.
   Keep source pins and license headers. Do not copy the old `.ko` files.
   The current amplifiers RPM already supplies `pixel6a_speaker_node.ko`.
   Add a CPU package for the thermal node if no existing package owns it.

2. Add a `pixel6a-runtime` source package to `pixel6a-copr/drivers/`.
   This is a proposed package. It is not yet available in COPR.
   Keep USB networking and root checks in `pixel6a-boot-support`.
   Put scripts in `/usr/libexec/pixel6a/` and units in
   `/usr/lib/systemd/system/`. Use device subpackages when their dependencies
   differ. Require the matching driver RPMs and kernel ABI.
   Add command dependencies such as `alsa-utils`, `pipewire-utils`, `dtc`,
   and `python3-gobject` to the subpackage that uses them.
   The image can then remove package names that become runtime dependencies.

3. Port the 26 helpers listed by `RUNTIME` and the units listed by `UNITS`.
   Also port the charge timer, storage helper, and MFC startup.
   Review the four archive inputs separately:
   `apply-speaker-calibration.py`, `gpio-chip-check.py`,
   `nfc-control.py`, and `nfc-test-window.py`.
   Replace `/usr/local` paths with the RPM paths.
   Use the modules installed by RPM and standard `modprobe` lookup.
   Remove assumptions about private module directories and a running phone.

4. Update startup dependencies for the UID 1000 session through `greetd`.
   The current NFC helper still checks `pixel6a-native-phosh.service`.
   Replace that retired service check before enabling NFC in the image.
   Enable hardware startup through RPM presets after its dependencies pass.
   Keep firmware, calibration, kernel ABI, and thermal checks.
   The old GPU helper accepts Mesa releases 3 and 4. COPR now supplies release 5.
   Check that release before changing the helper's accepted versions.

5. Keep device firmware and factory calibration outside public source.
   A local firmware RPM can own the required AOC, amplifier, Broadcom,
   and MFC firmware files. It must contain no credentials or calibration records.
   Read factory calibration from the device's `persist` partition read-only.
   Speakers must stay disabled until the protection firmware and calibration
   checks pass. Never load AOC firmware twice in one boot.

6. Add the missing `pixel6a-mfc-kernel51` and `pixel6a-gstreamer-v4l2`
   source packages to COPR. Keep the GStreamer override limited to Showtime.
   These package sources are absent from the current `drivers/` directory.

7. Build signed packages through COPR SCM. Do not build an SRPM on the host.
   Add the published runtime package names to the builder's DNF transaction.
   Remove the NFC disable command when its corrected startup passes.
   Select GLES2 and the private Mesa environment only after native startup passes.

The original exporter also selects debug power key behavior and extra Phosh
plugins. These settings are not enabled here. Power keys keep Fedora behavior.
The image disables idle locking and automatic idle suspend to match its
password-free initial session. Manual suspend still needs device tests.
Do not import recovery timers or old root desktop overrides as normal defaults.

Check the final image with a regular user boot, hardware startup, muted audio,
physical display wake, charge control, and a second boot.
The private manifest marks normal user boot as pending and suspend as unqualified.
Successful package resolution does not qualify these hardware functions.
