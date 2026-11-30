# c4-ea-homeassistant — Home Assistant and Music Assistant as an add-on for
# openhc-debian (openHC on the EA series with a Debian root).
#
# The add-on is addon/ as a tarball: install.sh, the Debian packages it adds,
# and the files it puts on the box. The openHC flasher installs it over SSH.

.PHONY: addon check install

addon: check
	mkdir -p output
	tar -C addon -czf output/openhc-ha.tar.gz .
	@tar -tzf output/openhc-ha.tar.gz | sed 's/^/  /'

check:
	sh -n addon/install.sh
	for f in addon/overlay/etc/init.d/* addon/overlay/opt/ha/bin/ha-install addon/overlay/opt/ha/bin/ma-install; do sh -n $$f; done
	python3 -m py_compile addon/overlay/opt/ha/bin/ohc-ha-discovery

# Install on a box: make install HOST=<ip> [MODE=music-assistant]
install: addon
	ssh root@$(HOST) 'rm -rf /tmp/ohc-ha && mkdir -p /tmp/ohc-ha && tar xzf - -C /tmp/ohc-ha && sh /tmp/ohc-ha/install.sh $(or $(MODE),home-assistant)' < output/openhc-ha.tar.gz
