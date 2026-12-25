#!/usr/bin/env bash
# SPDX-License-Identifier: MIT

die() { printf '%s\n' "$*" >&2; exit 1; }

namespace=(
    unshare --user --mount --pid --fork --kill-child --forward-signals
    --map-auto --map-root-user
)

enter_namespace() {
    if [[ $EUID -ne 0 ]]; then
        for tool in unshare newuidmap newgidmap; do
            command -v "$tool" >/dev/null || die "Install $tool on the build host."
        done
        exec "${namespace[@]}" -- bash -- "$0" "$@"
    fi
    local map mapped inner outer count
    for map in uid_map gid_map; do
        mapped=0
        while read -r inner outer count; do
            (( inner <= mapped )) || break
            (( inner + count <= mapped )) || mapped=$((inner + count))
        done < "/proc/self/$map"
        (( mapped >= 65536 )) || die "The $map must cover IDs 0 through 65535. Check /etc/subuid and /etc/subgid."
    done
}

unmount_root() {
    local command
    if mountpoint -q "$root" && ! umount --recursive "$root"; then
        printf 'Failed to unmount %s.\n' "$root" >&2
        printf 'Run this command from the host shell:\n' >&2
        printf -v command 'if mountpoint -q %q; then umount --recursive %q; fi' "$root" "$root"
        printf ' %q' "${namespace[@]}" -- bash -c "$command" >&2
        printf '\n' >&2
        return 1
    fi
}

prepare_root() {
    enter_namespace "$@"
    umask 022
    export LANG=C LC_ALL=C
    [[ -f /etc/os-release ]] || die 'Use a Fedora build host.'
    source /etc/os-release
    [[ $ID == fedora ]] || die 'Use a Fedora build host.'
    command -v dnf5 >/dev/null || die 'Install dnf5 on the build host.'
    if [[ $(uname -m) != aarch64 ]]; then
        grep -qx enabled /proc/sys/fs/binfmt_misc/qemu-aarch64 2>/dev/null ||
            die 'Use a Fedora aarch64 host or enable aarch64 execution with QEMU binfmt.'
        export DRACUT_LDCONFIG=true
    fi

    root=$work/root
    install -d -m 0700 "$work"
    cleanup() {
        local rc=$?
        unmount_root || { (( rc != 0 )) || rc=1; }
        return "$rc"
    }
    trap cleanup EXIT
    trap 'exit 130' INT
    trap 'exit 143' TERM
    unmount_root
    rm -rf -- "$root"
    mkdir -m 0755 -- "$root"
    mount --bind "$root" "$root"
    mount --make-private "$root"
    install -d -m 0755 "$root"/{proc,sys,dev,run}

    # Fresh mounts let cleanup unmount only this build root.
    mount -t proc proc "$root/proc"
    mount -t tmpfs tmpfs "$root/dev"
    for device in null zero full random urandom tty; do
        touch "$root/dev/$device"
        mount --bind "/dev/$device" "$root/dev/$device"
    done
    install -d -m 0755 "$root/dev/pts"
    install -d -m 1777 "$root/dev/shm"
    mount -t devpts -o newinstance,ptmxmode=0666,mode=0620,gid=5 devpts "$root/dev/pts"
    mount -t tmpfs -o mode=1777 tmpfs "$root/dev/shm"
    ln -s pts/ptmx "$root/dev/ptmx"
    ln -s /proc/self/fd "$root/dev/fd"
    ln -s /proc/self/fd/0 "$root/dev/stdin"
    ln -s /proc/self/fd/1 "$root/dev/stdout"
    ln -s /proc/self/fd/2 "$root/dev/stderr"
    for path in block bus class dev devices module; do
        install -d -m 0755 "$root/sys/$path"
        mount --bind "/sys/$path" "$root/sys/$path"
        mount -o remount,bind,ro "$root/sys/$path"
    done
    mount -t tmpfs tmpfs "$root/run"

    dnf=(
        dnf5 --releasever=45 --forcearch=aarch64 --installroot="$root"
        --repo=fedora,updates --setopt=install_weak_deps=false --setopt=gpgcheck=true -y
    )
    "${dnf[@]}" --use-host-config --nogpgcheck install fedora-gpg-keys
    fedora_key=file://$root/usr/share/pki/rpm-gpg/RPM-GPG-KEY-fedora-45-aarch64
    "${dnf[@]}" --use-host-config \
        --setopt="fedora.gpgkey=$fedora_key" --setopt="updates.gpgkey=$fedora_key" install \
        fedora-release dnf5-plugins
    install -m 0644 /etc/resolv.conf "$root/etc/resolv.conf"
    chroot "$root" dnf5 -y copr enable vorona/pixel6a-copr fedora-45-aarch64
    rm -- "$root/etc/resolv.conf"
    copr_repo=copr:copr.fedorainfracloud.org:vorona:pixel6a-copr
}
