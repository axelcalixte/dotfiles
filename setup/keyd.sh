#!/usr/bin/env bash
# Remaps the keyboard with keyd, see keyd.conf. Needs sudo, Silverblue only.
# Only for the user who runs it, see keyd-user.sh: keyd itself stays disabled,
# or it would start for everyone.
# Run it again after changing keyd.conf, or after a restart if it asks for one:
# keyd cannot be added live while a system update is waiting.
set -euo pipefail
cd "$(dirname "$0")"

if ! command -v keyd >/dev/null; then
  copr=https://copr.fedorainfracloud.org/coprs/alternateved/keyd/repo/fedora-$(rpm -E %fedora)/
  curl -fsSL "$copr" | sudo tee /etc/yum.repos.d/keyd.repo >/dev/null
  if ! sudo rpm-ostree install -y --idempotent --apply-live keyd; then
    echo "restart to finish installing keyd, then run this again" >&2
    exit 1
  fi
  sudo systemd-sysusers keyd.conf
fi

keyd check keyd.conf
sudo install -Dm644 keyd.conf /etc/keyd/default.conf
sudo install -Dm644 keyd.quirks /etc/libinput/local-overrides.quirks
sudo install -Dm755 keyd-user.sh /usr/local/bin/keyd-user
sudo install -Dm644 keyd-user@.service /etc/systemd/system/keyd-user@.service
sudo systemctl daemon-reload
sudo systemctl disable keyd
sudo systemctl stop keyd
sudo systemctl enable "keyd-user@$USER"
sudo systemctl restart "keyd-user@$USER"

gsettings set org.gnome.desktop.input-sources xkb-options "[]"
echo "keyd is on for $USER. Log out and in for the touchpad"
