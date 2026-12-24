# SPDX-License-Identifier: MIT
.PHONY: build check-boot vendor-boot

BOOT_IMAGE ?=
STOCK_VENDOR_BOOT ?=
VENDOR_OUT ?= out/vendor

build:
	bash build.sh

check-boot:
	bash check-boot.sh "$(BOOT_IMAGE)"

vendor-boot:
	bash build-vendor-boot.sh "$(STOCK_VENDOR_BOOT)" "$(VENDOR_OUT)"
