# Pixel 6a builder

Use a Fedora 45 host with DNF5, Internet access, Git, and Make.
A host administrator must install any missing build packages.

```sh
dnf5 --repo=fedora,updates install \
    android-tools \
    binutils \
    cpio \
    dracut \
    e2fsprogs \
    kmod \
    lz4 \
    rpm \
    shadow-utils \
    util-linux
```

Clone this repository. Run the build as your host user.
The script uses `unshare`, `newuidmap`, and `newgidmap`.
It maps the host user to UID and GID 0 in a private user namespace.
The host user needs at least 65535 subordinate UIDs and GIDs.
The first ranges in `/etc/subuid` and `/etc/subgid` supply these IDs.
The script checks that both mappings cover IDs 0 through 65535.
The build does not need `sudo` or container storage.

```sh
make build
```

To check the namespace and ID mappings, run:

```sh
unshare --user --mount --pid --fork --kill-child --forward-signals \
    --map-auto --map-root-user -- \
    bash -c 'id; cat /proc/self/uid_map /proc/self/gid_map'
```

The old Podman entry used the host storage configuration.
On this host, `/etc/containers/storage.conf` selects
`/run/containers/storage` and `/var/lib/containers/storage`.
The Podman database also selects `/run/libpod` for temporary files.
`XDG_RUNTIME_DIR` does not override these paths.
The `unshare` entry avoids this storage configuration.

The image uses Fedora 45. DNF skips signature
checks for the first transaction, which installs the Fedora signing
keys and their dependencies. The later transactions check signatures.
The builder uses `dnf5 copr enable` in the image root to add
`vorona/pixel6a-copr` for Fedora 45 aarch64.
DNF installs the signed driver RPMs, their matching `kernel-pixel6a` RPM,
and the Fedora desktop packages in one transaction.
The transaction also enables `fedora-cisco-openh264` for the full OpenH264 codec.
The boot image uses the kernel from the COPR package.

The image includes all 14 main packages from `pixel6a-copr/drivers/`:

| Function | RPM packages |
| --- | --- |
| Kernel and secure processors | `kernel-pixel6a`, `pixel6a-trusty-kernel51`, `pixel6a-gsa-kernel51` |
| Audio | `pixel6a-aoc-kernel51`, `pixel6a-amplifiers-kernel51` |
| Battery | `pixel6a-battery-kernel51` |
| Bluetooth and input | `pixel6a-bluetooth-input-kernel51` |
| Camera GPIO | `pixel6a-camera-gpio-kernel51` |
| Display and GPU | `pixel6a-display-native-kernel51`, `pixel6a-gpu-kernel51`, `pixel6a-mesa-g78` |
| NFC | `pixel6a-nfc-kernel51` |
| Phosh GDK and suspend mode | `pixel6a-phosh-gdk` |
| Wi-Fi | `pixel6a-wifi-vendor-kernel51` |

The amplifiers package requires AOC. AOC requires GSA. GSA requires Trusty.
The drivers require the matching kernel ABI. DNF supplies these dependencies.
The builder selects `pixel6a-gpu-kernel51` directly because Mesa also accepts
older GPU packages. The image does not include driver development packages.
It also includes the PipeWire daemon. The Phosh group alone does not install it
when weak dependencies are disabled.
The image includes the 37 Fedora packages listed by the private exporter.
DNF supplies packages that are already dependencies.
This adds the audio, camera, media, Settings, Files, and time tools.

The RPMs supply the modules, private Mesa libraries, and Phosh GDK settings.
Most driver RPMs do not supply hardware startup services.
The private exporter also supplies CPU limits, charge control, audio startup,
firmware, and calibration files. These files still need suitable RPM packages.
The MFC and GStreamer V4L2 packages from that exporter have no source directory
in this driver set.

The image contains `/.pixel6a-fedora-root`, which the packaged NFC helper checks.
The builder disables `pixel6a-nfc-setup51.service`. That service requires
`pixel6a-cpu-guard.service` and checks `pixel6a-native-phosh.service`.
These services are not supplied by this driver set.
The display configuration still selects the Pixman renderer.
Native display and GPU startup must be supplied before it can select GLES2.

The build host or CI runner must permit temporary mounts in the Fedora
root directory. A build without host root access also needs user namespaces.
On x86_64, enable QEMU binfmt for aarch64.

The builder copies the files in `system-config/` into the Fedora image.
The files in `config/` set the initramfs and boot parameters.
The user has UID 1000 and belongs to the `audio`, `video`, `render`, and `input` groups.
Settings launchers come from `/etc/skel`. `useradd` gives the user ownership
of these files. Dconf defaults start Phosh unlocked and disable idle suspend.
The image also loads the touchscreen module and supplies Wi-Fi interface names,
ALSA UCM profiles, WirePlumber settings, and muted audio defaults.
The UCM speaker path requires the runtime calibration marker.
ALSA restore services and their udev rule are disabled.
These audio settings need the packaged audio startup service before speakers work.
Systemd uses `/usr/lib/clock-epoch` to set the initial minimum clock value.
The builder enables SSH and Chrony with the Fedora unit files.
The builder disables `phrog.service` and selects `greetd.service` as the display manager.
The image requests SELinux relabeling on first boot.
`config/boot.cmdline` sets `enforcing=0`.
`system-config/etc/selinux/config` sets `SELINUX=permissive`.
These settings let the relabel service start before enforcement.
Wait for relabeling and the automatic restart. No manual label command is needed.

See [runtime package plan](docs/runtime-packages.md) for the remaining work.
The builder does not read a private runtime archive or copy native binary helpers.

Cleanup removes the temporary build files after recursive unmount succeeds.
If cleanup fails, run the printed command from the host shell.
It creates a user namespace with the same ID mappings.

Each successful build writes these files to a new `out/images.*` directory.

- `boot.img` contains the kernel and initramfs. It uses the filesystem UUID
  created for the matching `userdata.img`.
- `userdata.img` is an 8 GiB ext4 filesystem with Fedora 45, Phosh,
  the Pixel 6a driver RPMs, and the same initramfs.
