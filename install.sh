#!/usr/bin/env bash
set -e
pkg update -y && pkg install -y python tur-repo libc++ libyaml python-numpy curl jq && pkg install -y openblas
mkdir -p ~/termux_ai_wheels && cd ~/termux_ai_wheels
API="https://github.com"
curl -sL "$API" | jq -r '.assets[].browser_download_url' | grep '\.whl$' | xargs -n 1 curl -LO
pip install --no-deps --find-links=. *.whl && pip install typing-extensions diskcache jinja2 markupsafe annotated-types typing-inspection requests filelock packaging tqdm fsspec
