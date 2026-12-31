# Pixel 6a userdata image

Build userdata only:

```sh
make userdata
```

The output is `userdata.img` at the repository root. `make userdata.img`
selects that same file target. Make skips an existing image. Remove the
image or use `make -B userdata` to rebuild it.

The builder uses `scripts/root.sh` to create a Fedora 45 aarch64 root from
signed RPM packages. It copies `system-config/` into that root. Its fixed
work path is `build/userdata/`. It does not create boot or vendor images.
`make` and `make build` select all three image targets.

`pixel6a-runtime >= 1.0-55` supplies hardware settings and service presets.
Its dependencies select boot support, the drivers, the audio stack, the
H.264 decoder, and Phosh GDK. The builder applies the RPM presets.
`system-config/` contains image and desktop preferences.
The runtime owns the Phoc display settings and the Phosh Suspend button.
Fedora supplies the dconf profile. The builder keeps screen lock and idle
suspend settings. It updates dconf after copying the image preferences.
The runtime owns `/etc/pixel6a/session.conf`. The builder reads its user name
and UID, creates that account, and generates greetd automatic login from
`greetd.toml.in`. The default account is `pixel6a`, UID 1000.
See [session settings](../docs/runtime-packages.md#session-and-media-settings)
to select another account before a build.

Publish the required signed driver packages in COPR before this build.
The GStreamer RPM supplies the Video Player wrapper. The builder installs
GNOME Camera from the Fedora `snapshot` package. It also installs the
GStreamer and PipeWire libcamera backends and the GTK desktop portal.
The GTK portal package requires the main desktop portal. Camera release 6
supplies the manual sensor ID tests. Camera capture still needs sensor
and CSI tests. App installation does not prove capture.

`KERNEL_PACKAGE` selects the kernel package for both userdata and boot.
Its default is `kernel-pixel6a >= 7.3.0-24`. Use a release supported by the runtime
module packages. The boot kernel and userdata modules must match.

The ext4 image is 3 GiB. Its root mount uses `PARTLABEL=userdata`.
Systemd grows the filesystem to the partition size on first boot.
The runtime RPM supplies stock firmware extraction on the phone.
The cloud build needs no local firmware files or phone connection.

The host user owns the published image. The builder unmounts the root
before publication. Work files remain for inspection. `make clean`
removes them only after unmount succeeds. If unmount fails, run the
printed namespace command from the host shell.

Keep local SSH keys in `system-config/root/.ssh/authorized_keys` out of Git.
