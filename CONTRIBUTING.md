# Contributing

For installing, see the [README](README.md) and the [guide](docs/install.md).

## What the image is

[openhc-debian](https://github.com/The1TrueJoe/openhc-debian)'s image (openHC's
own bundle for the board, with a Debian root in place of Buildroot's) plus this
repo's **layer**, [`layer/`](layer):

- [`packages`](layer/packages): the Debian packages Home Assistant and Music
  Assistant need beyond openhc-debian's (ffmpeg, a few libraries for building
  requirements PyPI has no wheel of).
- [`hook.sh`](layer/hook.sh): uv, and the Python both run on (the plain x86-64
  build: the EA's Atom has no SSE4.2).
- [`overlay/`](layer/overlay):
  - `S97homeassistant`: Home Assistant Core on :8123. The first start installs
    it from PyPI into a venv on `/data` (`opt/ha/bin/ha-install`), and gives it
    HA's default config plus the screen's login (`opt/ha/configuration.yaml`).
  - `S98music-assistant`: Music Assistant on :8095 and one squeezelite player
    per openHC output (`opt/ha/bin/ma-install`).
  - `ohc-ha-discovery`: MQTT discovery for the IR, serial, Zigbee joining and
    the screen, which openHC's iod does not announce itself.
  - `S04swapfile`: a 1 GB swap file; Home Assistant, Music Assistant and the
    screen together fill an EA-3's memory.
  - `opt/ohc/display.conf`: the screen shows this box's Home Assistant when it
    is turned on.
  - `data/ohc/bluetooth.env`: the Bluetooth bridge's MQTT discovery on.

Versions: `/etc/ha-core.conf` and `/etc/music-assistant.conf`; bumping one
upgrades on the next start.

Everything else (the Debian base, openHC's services under systemd, AirPlay 2,
the on-screen web view, the first-boot guard) is openhc-debian's. Changes
there go to that repo.

## Building

```sh
git submodule update --init --recursive
make image BOARD=ea3-v1          # fetches openHC's bundle for openhc-debian's openHC commit (gh)
make image BOARD=ea3-v1 OPENHC_BUNDLE=path/to/openhc-ea3-v1-….zip
make boards                      # ea1-v1 ea1-v2 ea1-v2-poe ea3-v1 ea3-v2 ea5-v1 ea5-v2
```

`make image` runs openhc-debian's `debian/build.sh` with this repo's layer in a
privileged `debian:trixie` container and writes `output/openhc-ha-<board>.zip`.

CI publishes every push to main as the rolling `dev` pre-release (one
`openhc-ha-<board>-<sha>.zip` per board); a published release gets the same
zips, named with its tag. The openHC flasher installs the newest published
release, or `dev` until there is one.

**Keeping up** with openHC and the Debian base is a submodule bump of
openhc-debian (which pins openHC):

```sh
git -C openhc-debian fetch && git -C openhc-debian checkout <commit>
git submodule update --init --recursive
git add openhc-debian && git commit -m "openhc-debian: bump to <sha>"
```

## Music Assistant only

The flasher's **Music Assistant only** choice installs this same image and
writes `/etc/ohc-apps.conf` (`HOMEASSISTANT=off`) to the new root before its
first boot. `S97homeassistant` then neither installs nor starts Home
Assistant. Delete the file and run `/etc/init.d/S97homeassistant start` to add
Home Assistant later.

## Testing on a box

Install a CI image with the flasher's **Use my own image**, or from the CLI:

```sh
ohc-flash install <ip> --with home-assistant --images openhc-ha-<board>-<sha>.zip
```

Without `--images` the CLI downloads the newest image itself.
