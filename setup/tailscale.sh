#!/usr/bin/env bash
# Runs Tailscale in a container and connects this machine. Needs sudo, home only.
# Other machines are reached by address: the container cannot set up their names.
set -euo pipefail
cd "$(dirname "$0")"

sudo install -Dm644 tailscale.container /etc/containers/systemd/tailscale.container
sudo systemctl daemon-reload
sudo systemctl restart tailscale
sudo systemctl enable --now podman-auto-update.timer

# Prints a link to sign in, the first time only
sudo podman exec tailscale tailscale up --accept-dns=false
sudo podman exec tailscale tailscale status
