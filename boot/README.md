# Pixel 6a boot image

Build boot without userdata:

```sh
make boot
```

The output is `boot.img` at the repository root. `make boot.img` selects
that same file target. If the file exists, Make skips the build.
Remove the image or use `make -B boot` to rebuild it.

The builder uses the same Fedora bootstrap code as userdata. It installs
`pixel6a-boot-support >= 1.0-2` and the kernel from signed COPR RPMs into
`build/boot/root`. DNF installs the required systemd, dracut, USB, and
SSH tools. No desktop or userdata image is needed.

`KERNEL_PACKAGE` selects the COPR kernel package. Its default is
`kernel-pixel6a >= 7.3.0-24`. Userdata uses the same setting. Use a release supported
by the runtime drivers. The boot kernel and flashed userdata modules
must match.

`boot.cmdline` sets the boot parameters. `dracut.conf` sets the generic
initramfs modules. The boot support RPM selects the UFS drivers and blocks
firmware-dependent drivers. `BOOT_ARGS` adds extra parameters. Force a rebuild
when you change these inputs:

```sh
make -B boot BOOT_ARGS='rd.break=pre-mount'
```

The image uses `root=PARTLABEL=userdata`, header version 4, OS version
17.0.0, patch level 2026-12, legacy LZ4, and an AVB SHA256 hash footer.
The builder runs `check.sh` before publishing the image.

Put a public key in `system-config/root/.ssh/authorized_keys` to enable
initramfs SSH. Keep this local file out of commits. An empty file disables
initramfs SSH. The private host key stays under `build/boot/` and is reused.
The public `known_hosts` file is published beside `boot.img`.

All work files use fixed paths under `build/boot/`. The root is unmounted
on exit. Work files remain for inspection until the next build or
`make clean`. Dracut removes its own scratch directory after it runs.

Check the image separately:

```sh
make check-boot
```

The checker keeps its unpacked data under `build/check-boot/`. It checks
AVB, the boot header, boot parameters, and legacy LZ4. The builder also
compares the packed kernel and initramfs with the inputs. These checks
do not prove device startup.
