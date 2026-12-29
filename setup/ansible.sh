#!/usr/bin/env bash
# Installs Ansible for this user only, or updates it. No sudo.
# Needs uv: run ./install.sh uv first.
set -euo pipefail

PATH="$HOME/.local/bin:$PATH"
command -v uv >/dev/null || { echo "uv is missing, run ./install.sh uv first" >&2; exit 1; }

# ansible-core has most of the commands, netaddr is for the ipaddr filters
uv tool install --upgrade --python 3.14 ansible \
  --with-executables-from ansible-core --with netaddr
