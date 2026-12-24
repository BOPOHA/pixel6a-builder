#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
set -euo pipefail
export LC_ALL=C

destination=${1:?Supply the download directory.}
kernel=kernel-pixel6a-7.3-51.fc45.aarch64.rpm
copr=https://download.copr.fedorainfracloud.org/results/vorona/pixel6a-copr
fingerprint=E862739C4EC481D7AE90F7A8EC0B7E96A069ACA0
curl=(curl --fail --silent --show-error --location --retry 3 --connect-timeout 15 --max-time 300
      --proto '=https' --proto-redir '=https')

"${curl[@]}" --output "$destination/copr-key.gpg" "$copr/pubkey.gpg"
"${curl[@]}" --output "$destination/$kernel" \
    "$copr/fedora-45-aarch64/11572889-kernel-pixel6a/$kernel"

mkdir -m 0700 "$destination/gnupg" "$destination/rpmdb"
gpg --homedir "$destination/gnupg" --batch --with-colons \
    --show-keys "$destination/copr-key.gpg" > "$destination/key-info"
key=$(awk -F: '$1 == "pub" { primary = 1; next }
    $1 == "fpr" && primary { print $10; primary = 0 }' "$destination/key-info")
if [[ $key != "$fingerprint" ]]; then
    printf 'The COPR signing key has an unexpected fingerprint.\n' >&2
    exit 1
fi
rpmkeys --dbpath "$destination/rpmdb" --import "$destination/copr-key.gpg"
result=$(rpmkeys --dbpath "$destination/rpmdb" --checksig "$destination/$kernel")
if [[ $result != *'signatures OK'* || $result == *'NOT OK'* ]]; then
    printf 'The kernel RPM signature check failed.\n' >&2
    exit 1
fi
printf '%s\n' "$destination/$kernel"
