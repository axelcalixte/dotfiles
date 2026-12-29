# Python package manager, with uvx. Update with this script, not uv self update.
v=$(latest astral-sh/uv)
fetch uv "$v" "https://github.com/astral-sh/uv/releases/download/$v/uv-x86_64-unknown-linux-gnu.tar.gz" uv uvx
