# SPDX-License-Identifier: MIT
.PHONY: build boot check-boot vendor-boot

USERDATA_IMAGE ?=
BOOT_IMAGE ?=
STOCK_VENDOR_BOOT ?=
VENDOR_OUT ?= out/vendor

build:
	bash build.sh

boot:
	bash build-boot.sh "$(USERDATA_IMAGE)"

check-boot:
	bash check-boot.sh "$(BOOT_IMAGE)"

vendor-boot:
	bash build-vendor-boot.sh "$(STOCK_VENDOR_BOOT)" "$(VENDOR_OUT)"
