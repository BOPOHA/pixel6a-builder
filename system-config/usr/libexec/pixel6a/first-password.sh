#!/usr/bin/bash
# SPDX-License-Identifier: MIT
set -euo pipefail
umask 077

state=/var/lib/pixel6a/password-set
[[ ! -e $state ]] || exit 0
[[ $(id -u pixel6a) == 1000 ]] || exit 1
# Keep an existing password, including a locked password.
record=$(getent shadow pixel6a)
hash=${record#*:}
hash=${hash%%:*}
case "$hash" in ''|'!'|'!!'|'*') ;; *) exit 0 ;; esac
unset record hash

export XDG_RUNTIME_DIR=/run/user/1000
export DBUS_SESSION_BUS_ADDRESS=unix:path=$XDG_RUNTIME_DIR/bus
export WAYLAND_DISPLAY=wayland-0 GSK_RENDERER=cairo
for attempt in {1..120}; do
    [[ ! -S $XDG_RUNTIME_DIR/bus || ! -S $XDG_RUNTIME_DIR/$WAYLAND_DISPLAY ]] || break
    sleep 1
done
[[ -S $XDG_RUNTIME_DIR/bus && -S $XDG_RUNTIME_DIR/$WAYLAND_DISPLAY ]] || exit 1
dialog=(runuser -u pixel6a -- env
    "XDG_RUNTIME_DIR=$XDG_RUNTIME_DIR" "DBUS_SESSION_BUS_ADDRESS=$DBUS_SESSION_BUS_ADDRESS"
    "WAYLAND_DISPLAY=$WAYLAND_DISPLAY" GSK_RENDERER=cairo zenity)

while true; do
    # The dialog runs as the desktop user. Passwords stay in the pipe and memory.
    response=$("${dialog[@]}" --forms --title='Set your password' \
        --text='Set the password for pixel6a. Enter at least nine characters.' \
        --add-password='Password' --add-password='Repeat password' --separator=$'\n') || exit 0
    password=${response%%$'\n'*}
    confirmation=${response#*$'\n'}
    if [[ $response != *$'\n'* || $password != "$confirmation" || ${#password} -lt 9 ]]; then
        "${dialog[@]}" --error --text='Enter the same password twice. Use at least nine characters.' || exit 0
        continue
    fi
    if printf 'pixel6a:%s\n' "$password" | chpasswd; then
        unset response password confirmation
        install -d -m 0700 /var/lib/pixel6a
        install -m 0600 /dev/null "$state"
        "${dialog[@]}" --info --text='Your password is set. Use Settings to change it.' || true
        exit 0
    fi
    unset response password confirmation
    "${dialog[@]}" --error --text='The password was rejected. Select a different password.' || exit 0
done
