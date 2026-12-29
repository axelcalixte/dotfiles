#!/usr/bin/env bash
# Installs distrobox v2 in ~/.local, or updates it. No sudo.
# Only useful to run the Containerfile where Toolbx is not enough.
set -euo pipefail

curl -fsSL https://raw.githubusercontent.com/89luca89/distrobox/main/install |
  sh -s -- --v2 --prefix "$HOME/.local"
