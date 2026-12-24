# Pixel 6a builder

Use a Fedora aarch64 host with DNF5, Internet access, Git, and Make.
Install the build packages on the host.

```sh
sudo dnf5 --repo=fedora,updates install \
    android-tools \
    binutils \
    cpio \
    dracut \
    e2fsprogs \
    kmod \
    lz4 \
    policycoreutils \
    rpm \
    util-linux
```

Clone this repository and run the build as root or use passwordless sudo.

```sh
make build
```

The image uses Fedora 45. DNF skips signature
checks for the first transaction, which installs the Fedora signing
keys and their dependencies. The later transactions check signatures.
The builder uses `dnf5 copr enable` in the image root to add
`vorona/pixel6a-copr` and install the latest signed `kernel-pixel6a` RPM
for Fedora 45 aarch64. The boot image uses the kernel from that package.

The build host or CI runner needs mount permissions for the temporary
mounts in the Fedora root directory. On x86_64, enable QEMU binfmt for
aarch64.

The builder copies the files in `system-config/` into the Fedora image.
The files in `config/` set the initramfs and boot parameters.

Each successful build writes these files to a new `out/images.*` directory.

- `boot.img` contains the kernel and initramfs. It uses the filesystem UUID
  created for the matching `userdata.img`.
- `userdata.img` is an 8 GiB ext4 filesystem with Fedora 45, basic Phosh,
  and the same initramfs.
