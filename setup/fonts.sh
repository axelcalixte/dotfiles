#!/usr/bin/env bash
# Installs CommitMono and the Nerd Fonts symbols for this user only. No sudo.
# To update a font, change its version below and run this again.
set -euo pipefail

FONTS="$HOME/.local/share/fonts"
mkdir -p "$FONTS"
tmp=$(mktemp -d "$HOME/.local/share/.fonts.XXXXXX")
trap 'rm -rf "$tmp"' EXIT

# font name version type url: replaces any other version in ~/.local/share/fonts/name-*
font() {
  local name=$1 version=$2 type=$3 url=$4
  if [[ ! -d $FONTS/$name-$version ]]; then
    curl -fsSL "$url" -o "$tmp/$name.zip"
    mkdir "$tmp/$name"
    unzip -qj "$tmp/$name.zip" "*.$type" -d "$tmp/$name"
    rm -rf "$FONTS/$name"-*
    mv "$tmp/$name" "$FONTS/$name-$version"
  fi
  echo "$name $version"
}

commit=1.143 nerd=3.4.0
font CommitMono "$commit" otf "https://github.com/eigilnikolajsen/commit-mono/releases/download/v$commit/CommitMono-$commit.zip"
font NerdFontsSymbols "$nerd" ttf "https://github.com/ryanoasis/nerd-fonts/releases/download/v$nerd/NerdFontsSymbolsOnly.zip"

fc-cache "$FONTS"
