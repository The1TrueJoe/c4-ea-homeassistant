#!/bin/sh
# Add Home Assistant and Music Assistant to an EA running openhc-debian.
#
#   install.sh home-assistant      Home Assistant and Music Assistant
#   install.sh music-assistant     Music Assistant only
#
# The openHC flasher runs this over SSH after installing openhc-debian; it can
# also be run by hand, and again to update or switch (settings on /data stay).
# Needs the internet: Debian packages, uv and Python now, then on their first
# start Home Assistant and Music Assistant themselves (20-40 minutes on an EA).
set -eu
HERE=$(cd "$(dirname "$0")" && pwd)
MODE=${1:-home-assistant}
case "$MODE" in
    home-assistant|music-assistant) ;;
    *) echo "usage: $0 home-assistant|music-assistant" >&2; exit 2 ;;
esac
grep -q '^variant=debian' /etc/openhc-release 2>/dev/null || {
    echo "this box does not run openhc-debian (see /etc/openhc-release)" >&2; exit 1; }

echo ">> Debian packages"
export DEBIAN_FRONTEND=noninteractive
apt-get update -qq
# shellcheck disable=SC2046
apt-get install -y -qq --no-install-recommends $(grep -v '^#' "$HERE/packages") >/dev/null
apt-get clean -qq && rm -rf /var/lib/apt/lists/*

echo ">> uv, and the Python Home Assistant runs on"
UV_VERSION=0.13.10
PYTHON_VERSION=3.14
if [ "$(/usr/local/bin/uv --version 2>/dev/null | cut -d' ' -f2)" != "$UV_VERSION" ]; then
    curl -fsSL "https://github.com/astral-sh/uv/releases/download/$UV_VERSION/uv-x86_64-unknown-linux-musl.tar.gz" \
        | tar xz -C /usr/local/bin --strip-components=1
fi
# The plain x86_64 build, named: the EA's Atom has no SSE4.2.
UV_PYTHON_INSTALL_DIR=/opt/python-dist /usr/local/bin/uv python install -q \
    "cpython-$PYTHON_VERSION-linux-x86_64-gnu"
py=$(cd /opt/python-dist && ls -d cpython-*-linux-x86_64-gnu | grep -E '^cpython-[0-9]+\.[0-9]+\.[0-9]+' | sort -V | tail -1)
ln -sfn "python-dist/$py" /opt/python

echo ">> files"
first=true
[ -e /etc/ohc-apps.conf ] && first=false
# Scripts and versions always; the settings under /data only the first time.
(cd "$HERE/overlay" && find . -path ./data -prune -o -type f -print) | while read -r f; do
    mkdir -p "/${f%/*}"; cp --preserve=mode "$HERE/overlay/$f" "/$f"
done
mkdir -p /data && cp -rn --preserve=mode "$HERE/overlay/data/." /data/
if [ "$MODE" = music-assistant ]; then app=off url=http://localhost:8095/
else app=on url=http://localhost:8123/; fi
printf 'HOMEASSISTANT=%s\n' "$app" > /etc/ohc-apps.conf
# The screen (off until turned on in openHC's web page) shows the app.
if $first; then
    D=/opt/ohc/display.conf
    [ -e "$D" ] || printf 'OHC_DISPLAY_ENABLE=0\nOHC_DISPLAY_THEME=auto\n' > "$D"
    sed -i '/^OHC_DISPLAY_URL=/d' "$D"; echo "OHC_DISPLAY_URL=$url" >> "$D"
fi
sed -i 's/^variant=debian-\([a-z]*\).*/variant=debian-\1 homeassistant/' /etc/openhc-release

echo ">> starting"
/etc/init.d/S04swapfile start
if [ "$app" = off ]; then /etc/init.d/S97homeassistant stop >/dev/null 2>&1 || true
else /etc/init.d/S97homeassistant restart; fi
/etc/init.d/S98music-assistant restart
echo "done: $MODE. Its first start installs it, which takes a while; follow it with"
echo "  tail -f /data/ha/install.log /data/ma/install.log"
