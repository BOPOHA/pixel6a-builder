#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
set -euo pipefail
umask 022
export LANG=C LC_ALL=C

die() { printf '%s\n' "$*" >&2; exit 1; }

[[ $# == 1 && -s $1 ]] || die 'Usage: bash build-boot.sh USERDATA_IMAGE'
userdata=$(realpath -- "$1")
namespace=(
    unshare --user --mount --pid --fork --kill-child --forward-signals
    --map-auto --map-root-user
)
if [[ $EUID -ne 0 ]]; then
    for tool in unshare newuidmap newgidmap; do
        command -v "$tool" >/dev/null || die "Install $tool on the build host."
    done
    exec "${namespace[@]}" -- bash -- "${BASH_SOURCE[0]}" "$@"
fi

repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
export PIXEL6A_AUTHORIZED_KEYS= PIXEL6A_SSH_HOST_KEY=
if [[ -s $repo/system-config/root/.ssh/authorized_keys ]]; then
    command -v ssh-keygen >/dev/null || die 'Install openssh-clients on the build host.'
    ssh-keygen -l -f "$repo/system-config/root/.ssh/authorized_keys" >/dev/null
    export PIXEL6A_AUTHORIZED_KEYS=$repo/system-config/root/.ssh/authorized_keys
fi
for map in uid_map gid_map; do
    mapped=0
    while read -r inner outer count; do
        (( inner <= mapped )) || break
        (( inner + count <= mapped )) || mapped=$((inner + count))
    done < "/proc/self/$map"
    (( mapped >= 65536 )) || die "The $map must cover IDs 0 through 65535. Check /etc/subuid and /etc/subgid."
done
source /etc/os-release
[[ $ID == fedora ]] || die 'Use a Fedora build host.'
for tool in debugfs blkid readelf dnf5 dracut lz4 mkbootimg avbtool; do
    command -v "$tool" >/dev/null || die "Install $tool on the build host."
done
[[ $(blkid -p -s TYPE -o value "$userdata") == ext4 ]] || die 'Use an ext4 userdata image from this builder.'
if [[ $(uname -m) != aarch64 ]]; then
    grep -qx enabled /proc/sys/fs/binfmt_misc/qemu-aarch64 2>/dev/null ||
        die 'Use a Fedora aarch64 host or enable aarch64 execution with QEMU binfmt.'
    export DRACUT_LDCONFIG=true
fi

out=$repo/out
mkdir -p -m 0755 -- "$out"
work=$(mktemp -d "$out/.boot.XXXXXXXX")
root=$work/root
pair=$work/images
cleanup() {
    local rc=$? command
    if mountpoint -q "$root"; then
        if ! umount --recursive "$root"; then
            printf 'Failed to unmount %s.\n' "$root" >&2
            printf 'Run this command from the host shell:\n' >&2
            printf -v command 'if mountpoint -q %q; then umount --recursive %q || exit 1; fi; rm -rf -- %q' "$root" "$root" "$work"
            printf ' %q' "${namespace[@]}" -- bash -c "$command" >&2
            printf '\n' >&2
            (( rc != 0 )) || rc=1
            return "$rc"
        fi
    fi
    rm -rf -- "$work" || {
        printf 'Failed to remove %s. Run this command from the host shell:\n' "$work" >&2
        printf ' %q' "${namespace[@]}" -- rm -rf -- "$work" >&2
        printf '\n' >&2
        (( rc != 0 )) || rc=1
    }
    return "$rc"
}
trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

mkdir -m 0755 -- "$root"
mkdir -m 0700 -- "$pair"
# Read only the files needed for the RPM update and initramfs build.
(
    cd -- "$work"
    debugfs -R 'rdump /usr /etc root' "$userdata"
    debugfs -R 'dump /.pixel6a-fedora-root root/.pixel6a-fedora-root' "$userdata"
)
[[ -f $root/.pixel6a-fedora-root ]] || die 'Use a Fedora userdata image from this builder.'
grep -Eq '^ID=(fedora|"fedora")$' "$root/usr/lib/os-release" || die 'Use a Fedora userdata image.'
grep -Eq '^VERSION_ID=(45|"45")$' "$root/usr/lib/os-release" || die 'Use a Fedora 45 userdata image.'
readelf -h "$root/usr/bin/bash" | grep -Eq 'Machine:[[:space:]]+AArch64' || die 'Use an aarch64 userdata image.'
for path in bin sbin lib lib64; do
    ln -s "usr/$path" "$root/$path"
done

mount --bind "$root" "$root"
mount --make-private "$root"
install -d -m 0755 "$root"/{proc,dev,run,sys}
mount -t proc proc "$root/proc"
mount -t tmpfs tmpfs "$root/dev"
for device in null zero full random urandom tty; do
    touch "$root/dev/$device"
    mount --bind "/dev/$device" "$root/dev/$device"
done
mount -t tmpfs tmpfs "$root/run"

copr_repo=copr:copr.fedorainfracloud.org:vorona:pixel6a-copr
dnf5 --releasever=45 --forcearch=aarch64 --installroot="$root" \
    --repo="fedora,updates,$copr_repo" --setopt=install_weak_deps=false \
    --setopt=gpgcheck=true --setopt=tsflags=notriggers --best -y \
    install 'pixel6a-boot-support >= 1-6'

if [[ -n $PIXEL6A_AUTHORIZED_KEYS ]]; then
    export PIXEL6A_SSH_HOST_KEY=$work/ssh_host_ed25519_key
    ssh-keygen -q -t ed25519 -N '' -f "$PIXEL6A_SSH_HOST_KEY"
    awk '{print "172.16.42.1", $1, $2}' "$PIXEL6A_SSH_HOST_KEY.pub" > "$pair/known_hosts"
    chmod 0600 "$pair/known_hosts"
fi

kernel_images=("$root"/usr/lib/modules/*/Image.lz4)
[[ ${#kernel_images[@]} == 1 && -s ${kernel_images[0]} ]] || die 'Expected one Pixel 6a kernel image.'
kernel=${kernel_images[0]}
kernel_dir=${kernel%/*}
kernel_release=${kernel_dir##*/}
initramfs=$work/initramfs.img
boot=$pair/boot.img
mkdir "$work/dracut-conf"
install -m 0600 /dev/null "$work/dracut.log"
export DRACUT_INSTALL=/usr/lib/dracut/dracut-install
dracut --sysroot "$root" --tmpdir "$work" --conf "$repo/config/dracut.conf" \
    --confdir "$work/dracut-conf" --logfile "$work/dracut.log" \
    --no-hostonly --no-hostonly-cmdline --no-early-microcode --nostrip --lz4 \
    "$initramfs" "$kernel_release"
cmdline="$(< "$repo/config/boot.cmdline") root=PARTLABEL=userdata"
[[ -z $PIXEL6A_AUTHORIZED_KEYS ]] || cmdline+=' rd.debug'
[[ -z ${BOOT_ARGS:-} ]] || cmdline+=" $BOOT_ARGS"
mkbootimg --header_version 4 --os_version 17.0.0 --os_patch_level 2026-12 \
    --kernel "$kernel" --ramdisk "$initramfs" --cmdline "$cmdline" --output "$boot"
read -r salt _ < <(sha256sum "$boot")
avbtool add_hash_footer --image "$boot" --partition_name boot \
    --partition_size 67108864 --algorithm NONE --hash_algorithm sha256 --salt "$salt"
chmod 0600 "$boot"
bash "$repo/check-boot.sh" "$boot" "$kernel" "$initramfs"

umount --recursive "$root"
chown 0:0 "$pair" "$pair/"*
published=$out/images.${work##*.}
mv --update=none-fail -T -- "$pair" "$published"
printf 'Built %s/boot.img. Use it with %s.\n' "$published" "$userdata"
