#!/usr/bin/env bash
# Installs Claude Code for this user only, with its official installer. No sudo.
# It then updates itself.
set -euo pipefail

if [[ -x $HOME/.local/bin/claude ]]; then
  echo "already installed, claude updates itself"
  exit
fi
curl -fsSL https://claude.ai/install.sh | bash
