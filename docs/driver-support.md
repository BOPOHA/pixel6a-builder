# Pixel 6a driver checks

These results apply to the current Fedora 45 phone with kernel
`7.3.0-pixel6a.51.fc45.aarch64`. The builder contains the same startup
settings. A new image still needs a clean install test. Firmware extraction
from retained super storage has local tests only. Device tests are pending.

| Function | Current result | Remaining test or limit |
| --- | --- | --- |
| Boot and storage | Fedora mounts userdata. USB SSH works. The user confirms reboot. | Test the new 3 GiB image and first-boot growth. |
| Display and touch | Native DSI and Phosh run. The user confirms screen output. | The user confirms screen-off wake during background video playback. Repeat cold boot tests. |
| Brightness | Logind changes 600 to 300 and restores 600. The user confirms the slider changes screen light. | Repeat after a clean install. |
| GPU | Mali-G78 Panfrost passes three shader and pixel checks. | Dynamic clocks and system suspend remain open. |
| Battery | Valid battery data and UPower reporting work. The user confirms the percentage. | Test unplugged use and cold boot without USB. |
| Charge control | The protected 80% policy runs. Charging stays inhibited above the limit. | Observe charging below 78% and stopping at 80%. |
| CPU | Three thermal zones, frequency limits, and the guard run. | Full stock limits and real hot-trip tests remain open. |
| Wi-Fi | The user confirms connection, routing, 440 Mbps download, and 230 Mbps upload. | Repeat reconnect and cold boot. |
| Bluetooth | Firmware startup and the 921600 baud setting pass. The controller is powered. | The user confirms Bluetooth mouse input. Headset sound and long Wi-Fi coexistence need physical tests. |
| Audio | All 69 AOC services and both factory calibration checks pass. Desktop audio starts muted. | The user confirms speaker playback and volume keys. The user confirms full volume with stock gain 17. Microphone and Bluetooth audio need physical tests. |
| Video | Signed MFC and GStreamer packages are installed. The H.264 decoder node starts and decodes a generated 1080p clip. | Hardware decoding continues after seeks to two seconds and zero. Test Video Player with a longer clip. |
| NFC | The controller registers. No card command was sent. | Test tag detection. |
| Camera GPIO | The GPIO driver registers with all outputs off. | Camera capture is not implemented. |
| Settings | The user confirms Settings works. | Test the remaining panels. |
| Password setup | The user sets a password through the first-use dialog. | Repeat on a new image. |

Modem, GNSS, vibration, external USB-C display, and hardware RTC are not
qualified. System suspend remains open. Keep automatic suspend disabled.
Enforcing SELinux remains open. The image uses permissive mode.

For physical tests, check what you see or hear on the phone. A compositor
capture does not prove panel output. A decoder node does not prove video
playback. Record failures and skipped tests.

The image contains no normal hardware test recovery timer. Each active
hardware probe uses a separate 180-second timer. Stop that timer only after
USB SSH, Phosh, and protection services pass. Keep the charge policy timer
active during normal use.
