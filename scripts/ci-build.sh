#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
set -euo pipefail
export LANG=C LC_ALL=C

die() { printf '%s\n' "$*" >&2; exit 1; }

[[ ${GITHUB_ACTIONS:-} == true && $EUID == 0 ]] ||
    die 'Run this script in the GitHub Actions build container.'
[[ $(uname -m) == aarch64 ]] || die 'Use an aarch64 runner.'
[[ ${BUILD_UID:-} =~ ^[1-9][0-9]*$ && ${BUILD_GID:-} =~ ^[1-9][0-9]*$ ]] ||
    die 'Set BUILD_UID and BUILD_GID to the runner user IDs.'
cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.."

dnf5 -y --refresh --setopt=gpgcheck=true upgrade
dnf5 -y --setopt=gpgcheck=true install \
    android-tools binutils cpio diffutils dracut dtc e2fsprogs gawk git kmod lz4 make \
    openssh-clients rpm shadow-utils util-linux

# Permit user namespaces on this temporary GitHub runner.
apparmor_setting=/proc/sys/kernel/apparmor_restrict_unprivileged_userns
if [[ -f $apparmor_setting && $(< "$apparmor_setting") != 0 ]]; then
    printf '0\n' > "$apparmor_setting"
fi

if ! getent group "$BUILD_GID" >/dev/null; then
    groupadd --gid "$BUILD_GID" ci-builder
fi
useradd --uid "$BUILD_UID" --gid "$BUILD_GID" --create-home --no-log-init \
    -K SUB_UID_COUNT=65536 -K SUB_GID_COUNT=65536 ci-builder

# Check the mappings before the image builds start.
runuser --user ci-builder -- \
    unshare --user --mount --pid --fork --map-auto --map-root-user -- \
    bash -c 'source scripts/root.sh; enter_namespace; id; cat /proc/self/uid_map /proc/self/gid_map'
runuser --user ci-builder -- make build
