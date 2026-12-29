#!/usr/bin/env bash
# Installs Node, pnpm and the global npm tools for this user only, or updates them.
# Needs fnm: run ./install.sh fnm first. No sudo.
set -euo pipefail

PATH="$HOME/.local/bin:$PATH"
command -v fnm >/dev/null || { echo "fnm is missing, run ./install.sh fnm first" >&2; exit 1; }

fnm install 24
eval "$(fnm env --shell bash)"
fnm use 24
fnm default 24

export COREPACK_ENABLE_DOWNLOAD_PROMPT=0
corepack enable pnpm
corepack install -g pnpm@latest

export PNPM_HOME="${PNPM_HOME:-$HOME/.local/share/pnpm}"
export PATH="$PNPM_HOME/bin:$PNPM_HOME:$PATH"
mkdir -p "$PNPM_HOME"
pnpm add -g \
  @angular/cli @angular/language-server \
  @vtsls/language-server vscode-langservers-extracted
