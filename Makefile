# SPDX-License-Identifier: MIT
.DEFAULT_GOAL := build
.DELETE_ON_ERROR:
.NOTPARALLEL:
.PHONY: build userdata boot vendor vendor-boot check-boot flash clean

KERNEL_PACKAGE ?= kernel-pixel6a >= 7.3.0-20
BOOT_IMAGE ?= boot.img
export KERNEL_PACKAGE BOOT_ARGS FASTBOOT_SERIAL

build: userdata.img boot.img vendor_boot.img
userdata: userdata.img
boot: boot.img
vendor: vendor_boot.img
vendor-boot: vendor

userdata.img:
	bash userdata/build.sh

boot.img:
	bash boot/build.sh

vendor_boot.img:
	bash vendor-boot/build.sh

check-boot:
	bash boot/check.sh "$(BOOT_IMAGE)"

flash: build
	bash scripts/flash.sh

clean:
	bash scripts/clean.sh
