#!/usr/bin/env bash
# Installs the apps of appimages.txt through Gear Lever, for this user only. No sudo.
# Needs Gear Lever: run ./setup/flatpaks.sh first. Only installs: the
# apps update themselves.
set -euo pipefail
cd "$(dirname "$0")"

gearlever() { flatpak run it.mijorus.gearlever "$@" </dev/null; }
flatpak info it.mijorus.gearlever &>/dev/null ||
  { echo "Gear Lever is missing, run ./setup/flatpaks.sh first" >&2; exit 1; }

installed=$(gearlever --list-installed)
tmp=$(mktemp -d "$HOME/.local/share/.appimages.XXXXXX")
trap 'rm -rf "$tmp"' EXIT

while IFS= read -r line; do
  name=${line%% = *} url=${line#* = }
  if grep -q "^$name" <<< "$installed"; then
    echo "$name is already installed"
    continue
  fi
  if [[ $url != https://* ]]; then
    url=$(curl -fsSL "https://api.github.com/repos/$url/releases/latest" |
      grep -oP '"browser_download_url": *"\K[^"]*x86_64\.AppImage(?=")')
  fi
  echo "downloading $name"
  curl -fL# "$url" -o "$tmp/$name.AppImage"
  gearlever --integrate "$tmp/$name.AppImage" --yes
done < <(grep -v -e '^#' -e '^$' appimages.txt)
