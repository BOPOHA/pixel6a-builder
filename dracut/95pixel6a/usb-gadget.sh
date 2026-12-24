#!/usr/bin/bash
# SPDX-License-Identifier: MIT
set -euo pipefail
shopt -s nullglob

read -ra cmdline < /proc/cmdline
mode=ecm
for arg in "${cmdline[@]}"; do
    case "$arg" in
        rd.pixel6a.usb=ecm) mode=ecm ;;
        rd.pixel6a.usb=rndis) mode=rndis ;;
    esac
done

if ! mountpoint -q /sys/kernel/config; then
    mount -t configfs configfs /sys/kernel/config
fi
for ((attempt = 0; attempt < 150; attempt++)); do
    controllers=(/sys/class/udc/*)
    if (( ${#controllers[@]} )); then
        break
    fi
    sleep 0.1
done
if (( ${#controllers[@]} != 1 )); then
    echo 'Expected one USB device controller.' >&2
    exit 1
fi

gadget=/sys/kernel/config/usb_gadget/pixel6a
mkdir -p "$gadget"
cd "$gadget"
if [[ -n $(< UDC) ]]; then
    printf '\n' > UDC
fi
printf '0x1d6b\n' > idVendor
printf '0x0104\n' > idProduct
mkdir -p strings/0x409 configs/c.1 "functions/$mode.0"
printf 'Fedora\n' > strings/0x409/manufacturer
printf 'Pixel 6a initramfs\n' > strings/0x409/product
printf '02:00:00:42:00:01\n' > "functions/$mode.0/dev_addr"
printf '02:00:00:42:00:02\n' > "functions/$mode.0/host_addr"
if [[ ! -L configs/c.1/network ]]; then
    ln -s "$gadget/functions/$mode.0" configs/c.1/network
fi
printf '%s\n' "${controllers[0]##*/}" > UDC
interface=$(< "functions/$mode.0/ifname")
ip link set dev "$interface" up
ip address replace 172.16.42.1/24 dev "$interface"
