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
`vorona/pixel6a-copr` and install the latest signed `kernel-pixel6a` RPM
for Fedora 45 aarch64. The boot image uses the kernel from that package.

The build host or CI runner must permit temporary mounts in the Fedora
root directory. A build without host root access also needs user namespaces.
On x86_64, enable QEMU binfmt for aarch64.

The builder copies the files in `system-config/` into the Fedora image.
The files in `config/` set the initramfs and boot parameters.
The builder disables `phrog.service` and selects `greetd.service` as the display manager.
The image requests SELinux relabeling on first boot.
`config/boot.cmdline` sets `enforcing=0`.
`system-config/etc/selinux/config` sets `SELINUX=permissive`.
These settings let the relabel service start before enforcement.
Wait for relabeling and the automatic restart. No manual label command is needed.

Cleanup removes the temporary build files after recursive unmount succeeds.
If cleanup fails, run the printed command from the host shell.
It creates a user namespace with the same ID mappings.

Each successful build writes these files to a new `out/images.*` directory.

- `boot.img` contains the kernel and initramfs. It uses the filesystem UUID
  created for the matching `userdata.img`.
- `userdata.img` is an 8 GiB ext4 filesystem with Fedora 45, basic Phosh,
  and the same initramfs.
