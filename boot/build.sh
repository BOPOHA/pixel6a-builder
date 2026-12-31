#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
set -euo pipefail

dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
repo=${dir%/*}
source "$repo/scripts/root.sh"
[[ $# == 0 ]] || die 'Usage: bash boot/build.sh'
for tool in dracut lz4 readelf mkbootimg unpack_bootimg avbtool; do
    command -v "$tool" >/dev/null || die "Install $tool on the build host."
done
work=$repo/build/boot
prepare_root "$@"
"${dnf[@]}" --repo="$copr_repo" --best install \
    "${KERNEL_PACKAGE:-kernel-pixel6a >= 7.3.0-24}" 'pixel6a-boot-support >= 1.0-2' \
    policycoreutils
readelf -h "$root/usr/bin/bash" | grep -Eq 'Machine:[[:space:]]+AArch64' || die 'Use an aarch64 root.'

export PIXEL6A_AUTHORIZED_KEYS= PIXEL6A_SSH_HOST_KEY=
if [[ -s $repo/system-config/root/.ssh/authorized_keys ]]; then
    command -v ssh-keygen >/dev/null || die 'Install openssh-clients on the build host.'
    ssh-keygen -l -f "$repo/system-config/root/.ssh/authorized_keys" >/dev/null
    export PIXEL6A_AUTHORIZED_KEYS=$repo/system-config/root/.ssh/authorized_keys
    export PIXEL6A_SSH_HOST_KEY=$work/ssh_host_ed25519_key
    if [[ ! -s $PIXEL6A_SSH_HOST_KEY ]]; then
        ssh-keygen -q -t ed25519 -N '' -f "$PIXEL6A_SSH_HOST_KEY"
    fi
    awk '{print "172.16.42.1", $1, $2}' "$PIXEL6A_SSH_HOST_KEY.pub" > "$work/known_hosts"
    chmod 0600 "$work/known_hosts"
fi

kernel_images=("$root"/usr/lib/modules/*/Image.lz4)
[[ ${#kernel_images[@]} == 1 && -f ${kernel_images[0]} && -s ${kernel_images[0]} ]] || die 'Expected one Pixel 6a kernel image.'
kernel=${kernel_images[0]}
kernel_dir=${kernel%/*}
kernel_release=${kernel_dir##*/}
initramfs=$work/initramfs.img
boot=$work/boot.img
mkdir -p "$work/dracut-conf"
install -m 0600 /dev/null "$work/dracut.log"
export DRACUT_INSTALL=/usr/lib/dracut/dracut-install
dracut --force --sysroot "$root" --tmpdir "$work" --conf "$dir/dracut.conf" \
    --confdir "$work/dracut-conf" --logfile "$work/dracut.log" \
    --no-hostonly --no-hostonly-cmdline --no-early-microcode --nostrip --lz4 \
    "$initramfs" "$kernel_release"
cmdline="$(< "$dir/boot.cmdline") root=PARTLABEL=userdata"
[[ -z $PIXEL6A_AUTHORIZED_KEYS ]] || cmdline+=' rd.debug'
[[ -z ${BOOT_ARGS:-} ]] || cmdline+=" $BOOT_ARGS"
mkbootimg --header_version 4 --os_version 17.0.0 --os_patch_level 2026-12 \
    --kernel "$kernel" --ramdisk "$initramfs" --cmdline "$cmdline" --output "$boot"
read -r salt _ < <(sha256sum "$boot")
avbtool add_hash_footer --image "$boot" --partition_name boot \
    --partition_size 67108864 --algorithm NONE --hash_algorithm sha256 --salt "$salt"
chmod 0600 "$boot"
bash "$dir/check.sh" "$boot" "$kernel" "$initramfs"
unmount_root
chown 0:0 "$boot"
if [[ -n $PIXEL6A_AUTHORIZED_KEYS ]]; then
    chown 0:0 "$work/known_hosts"
    mv -fT -- "$work/known_hosts" "$repo/known_hosts"
else
    rm -f -- "$repo/known_hosts"
fi
mv -fT -- "$boot" "$repo/boot.img"
printf 'Built %s/boot.img with kernel %s.\n' "$repo" "$kernel_release"
