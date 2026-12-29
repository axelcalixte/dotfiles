#!/usr/bin/env bash
# Applies gnome.ini and installs the GNOME extensions. No sudo.
set -euo pipefail
cd "$(dirname "$0")"

dconf load / < gnome.ini
echo "settings applied"

for extension in nightthemeswitcher@romainvigier.fr; do
  if ! gnome-extensions info "$extension" &>/dev/null; then
    # GNOME asks for confirmation on screen. The call can report an error even
    # when it worked, so check the result instead.
    gdbus call --session --timeout 60 \
      --dest org.gnome.Shell.Extensions \
      --object-path /org/gnome/Shell/Extensions \
      --method org.gnome.Shell.Extensions.InstallRemoteExtension "$extension" >/dev/null || true
    sleep 2
    gnome-extensions info "$extension" &>/dev/null || { echo "$extension: not installed" >&2; exit 1; }
  fi
  gnome-extensions enable "$extension"
  echo "$extension enabled"
done
