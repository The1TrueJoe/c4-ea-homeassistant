#!/usr/bin/env bash
# openhc-debian runs this on the build host with the root at $R: uv, and the
# Python Home Assistant and Music Assistant run on (the plain x86-64 build:
# the EA's Atom has no SSE4).
set -euo pipefail
UV_VERSION=${UV_VERSION:-0.13.10}
curl -fsSL "https://github.com/astral-sh/uv/releases/download/$UV_VERSION/uv-x86_64-unknown-linux-musl.tar.gz" \
    | tar xz -C "$R/usr/local/bin" --strip-components=1
# Name the plain x86_64 build: on a newer CPU uv would pick an x86_64_v3 one.
UV_PYTHON_INSTALL_DIR="$R/opt/python-dist" "$R/usr/local/bin/uv" python install \
    "cpython-${PYTHON_VERSION:-3.14}-linux-x86_64-gnu"
py=$(cd "$R/opt/python-dist" && ls -d cpython-*-linux-x86_64-gnu | grep -E '^cpython-[0-9]+\.[0-9]+\.[0-9]+' | sort -V | tail -1)
ln -sfn "python-dist/$py" "$R/opt/python"
