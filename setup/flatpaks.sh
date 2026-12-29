#!/usr/bin/env bash
# Installs the apps of flatpaks.txt for this user only, even if a system-wide copy
# exists. Never touches the system installation, no sudo.
set -euo pipefail
cd "$(dirname "$0")"

flatpak remote-add --user --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo

missing=()
while read -r app; do
  flatpak info --user "$app" &>/dev/null || missing+=("$app")
done < <(grep -v -e '^#' -e '^$' flatpaks.txt)

if (( ${#missing[@]} )); then
  flatpak install --user -y flathub "${missing[@]}"
else
  echo "all apps are already installed for this user"
fi
