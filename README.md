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
    podman \
    rpm \
    util-linux
```

Clone this repository. Run the build as your host user.
The script uses `podman unshare` to map the host user to UID and GID 0.
The host user needs ranges in `/etc/subuid` and `/etc/subgid`.
You can also run the build as root.

```sh
make build
```

The image uses Fedora 45. DNF skips signature
checks for the first transaction, which installs the Fedora signing
keys and their dependencies. The later transactions check signatures.
The builder uses `dnf5 copr enable` in the image root to add
`vorona/pixel6a-copr` and install the latest signed `kernel-pixel6a` RPM
for Fedora 45 aarch64. The boot image uses the kernel from that package.

The build host or CI runner must permit temporary mounts in the Fedora
root directory. A build without host root access also needs user namespaces.
On x86_64, enable QEMU binfmt for aarch64.

The builder copies the files in `system-config/` into the Fedora image.
The files in `config/` set the initramfs and boot parameters.
The image requests SELinux relabeling on first boot.
The system restarts after relabeling.

Each successful build writes these files to a new `out/images.*` directory.

- `boot.img` contains the kernel and initramfs. It uses the filesystem UUID
  created for the matching `userdata.img`.
- `userdata.img` is an 8 GiB ext4 filesystem with Fedora 45, basic Phosh,
  and the same initramfs.
