#!/data/data/com.termux/files/usr/bin/bash
set -e

REPO="ZephyrStrike/Termux-ARM64-AI-LLM-wheels"
WHEEL_DIR="$(mktemp -d)"
trap 'rm -rf "$WHEEL_DIR"' EXIT

# Fetch latest release .whl assets via GitHub API and install
WHEEL_URLS=$(curl -fsSL "https://github.com" \
    | python -c 'import sys, json; print("\n".join(a["browser_download_url"] for a in json.load(sys.stdin).get("assets", []) if a["name"].endswith(".whl")))')

cd "$WHEEL_DIR"
for url in $WHEEL_URLS; do curl -fLO "$url"; done

pip install --no-deps "$WHEEL_DIR"/*.whl
