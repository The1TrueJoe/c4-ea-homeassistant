# c4-ea-homeassistant — Home Assistant and Music Assistant on openhc-debian.
#
# The image is openhc-debian's (openHC's EA bundle with a Debian root) plus
# this repo's layer: layer/packages, layer/overlay, layer/hook.sh.

BOARD ?= ea3-v1
BOARDS := $(shell openhc-debian/build/boards.sh 2>/dev/null)
# An openHC bundle (.zip or folder) for $(BOARD). Unset: download the one for
# openhc-debian's openHC commit (needs gh).
OPENHC_BUNDLE ?=
OUT ?= output/openhc-ha-$(BOARD).zip

.PHONY: help boards bundle image

help:
	@echo "c4-ea-homeassistant — Home Assistant on openhc-debian"
	@echo ""
	@echo "  make image  [BOARD=...] [OPENHC_BUNDLE=path]   build $(OUT)"
	@echo "  make bundle [BOARD=...]                        fetch openHC's bundle for openhc-debian's openHC commit"
	@echo ""
	@echo "  current BOARD=$(BOARD)   (openHC EA boards: $(BOARDS))"

boards:
	@openhc-debian/build/boards.sh

bundle:
	openhc-debian/build/openhc-bundle.sh $(BOARD) output/openhc-$(BOARD).zip

image: $(if $(OPENHC_BUNDLE),,bundle)
	docker run --rm --privileged --platform linux/amd64 -v "$(CURDIR)":/repo -w /repo debian:trixie \
		sh -c 'apt-get update -qq && apt-get install -y -qq mmdebstrap e2fsprogs unzip zip curl ca-certificates >/dev/null && ln -sf bash /bin/sh && \
		       openhc-debian/debian/build.sh "$(or $(OPENHC_BUNDLE),output/openhc-$(BOARD).zip)" "$(OUT)" layer'
