# Pixel 6a builder

Use a Fedora aarch64 host with DNF5, Internet access, Git, and Make.
Clone this repository and run the build.

```sh
make build
```

Use an account with sudo access or a root shell. The build installs the
required host packages. The image uses Fedora 45. DNF skips signature
checks for the first transaction, which installs the Fedora signing
keys and their dependencies. The later transactions check signatures.
The builder uses `dnf5 copr enable` in the image root to add
`vorona/pixel6a-copr` and install the signed kernel 51 RPM.

The host needs a free loop device. On an x86_64 host, enable QEMU binfmt
for aarch64 before the build.

Each successful build writes these files to a new `out/images.*` directory.

- `boot.img` contains the kernel and initramfs. It selects userdata by its
  GPT partition label.
- `userdata.img` is an 8 GiB ext4 filesystem with Fedora 45, basic Phosh,
  and the same initramfs.
- `SHA256SUMS` contains the checksums for both images.

The build verifies the kernel RPM signature and Android boot image hash.
It runs `e2fsck` before it publishes the pair. The base image uses simpledrm
and a local Phosh session. Full device firmware and hardware qualification
are separate work.
