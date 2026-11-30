# Contributing

For installing, see the [README](README.md) and the [guide](docs/install.md).

## What the add-on is

Home Assistant and Music Assistant for a box running
[openhc-debian](https://github.com/The1TrueJoe/openhc-debian) (openHC's EA
image with a Debian root). Everything else, from the Debian base and openHC's
services to AirPlay 2 and the on-screen web view, is openhc-debian's.

[`addon/`](addon), packed as `openhc-ha.tar.gz`:

- [`install.sh`](addon/install.sh) `home-assistant|music-assistant`: installs
  [`packages`](addon/packages) with apt, uv and the Python both apps run on
  (the plain x86-64 build: the EA's Atom has no SSE4.2), copies the overlay,
  points the screen at the app on first install, and starts it all. Run again,
  it updates or switches; settings under `/data` stay.
- [`overlay/`](addon/overlay):
  - `S97homeassistant`: Home Assistant Core on :8123. Its first start installs
    it from PyPI into a venv on `/data` (`opt/ha/bin/ha-install`) and gives it
    HA's default config plus the screen's login (`opt/ha/configuration.yaml`).
    `HOMEASSISTANT=off` in `/etc/ohc-apps.conf` (Music Assistant only) keeps it
    off.
  - `S98music-assistant`: Music Assistant on :8095 and one squeezelite player
    per openHC output (`opt/ha/bin/ma-install`).
  - `ohc-ha-discovery`: MQTT discovery for the IR, serial, Zigbee joining and
    the screen, which openHC's iod does not announce itself.
  - `S04swapfile`: a 1 GB swap file; Home Assistant, Music Assistant and the
    screen together fill an EA-3's memory.
  - `data/ohc/bluetooth.env`: the Bluetooth bridge's MQTT discovery on.

The start scripts are openHC-style `/etc/init.d/S??` scripts, so openhc-debian
starts them at boot with openHC's own. Versions: `/etc/ha-core.conf` and
`/etc/music-assistant.conf`; bumping one upgrades on the next start.

## Building and testing

```sh
make addon                                   # check the scripts, write output/openhc-ha.tar.gz
make install HOST=<ip>                       # pack it and install it on a box running openhc-debian
make install HOST=<ip> MODE=music-assistant
```

CI checks and packs it on every push, publishes main's as the rolling `dev`
pre-release, and attaches it to a published release. The openHC flasher takes
the add-on from the newest release that has it (else `dev`).

v0.1.0 shipped as full images per board, built on what is now openhc-debian.
