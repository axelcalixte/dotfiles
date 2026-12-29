#!/usr/bin/env bash
# Runs Syncthing in a container, for this user only. No sudo.
# Uses the identity and settings of ~/.local/state/syncthing, or creates them.
set -euo pipefail
cd "$(dirname "$0")"

# Two copies must never share the same settings
if ! systemctl --user --quiet is-active syncthing && pgrep -u "$UID" -x syncthing >/dev/null; then
  echo "Syncthing is already running outside of this setup, stop it first" >&2
  exit 1
fi

mkdir -p "$HOME/Sync" "$HOME/.local/state/syncthing"
install -Dm644 syncthing.container "$HOME/.config/containers/systemd/syncthing.container"
systemctl --user daemon-reload
systemctl --user restart syncthing
systemctl --user enable --now podman-auto-update.timer
echo "Syncthing is on http://127.0.0.1:8384"
