#!/usr/bin/env bash
# Makes every link in the home folder. Downloads nothing, safe to run again.
#
#   scripts/*  and  ~/.local/opt/*/bin/*       -> ~/.local/bin/
#   configs/*/dot-*  and  ~/.local/opt/*/dot-* -> ~/.*   (dot-config/x -> .config/x)
#
# Existing files are never overwritten: they are reported and left alone.
# ./link.sh -n only prints what it would do.
# What is in skip.txt is not linked, and its links are removed: see .gitignore.
set -uo pipefail
shopt -s nullglob

DOTS=$(cd "$(dirname "$0")" && pwd)
OPT="$HOME/.local/opt"
BIN="$HOME/.local/bin"
dry='' skipped=0
skip=$'\n'$(cat "$DOTS/skip.txt" 2>/dev/null)$'\n'
[[ ${1:-} == -n ]] && dry=echo

ours() { [[ $1 == "$DOTS"/* || $1 == "$OPT"/* ]]; }

unwanted() {
  local name=${1#"$DOTS"/}
  case $1 in
    "$OPT"/*) name=${1#"$OPT"/} name=programs/${name%%/*} ;;
    "$DOTS"/configs/*) name=${name#configs/} name=configs/${name%%/*} ;;
  esac
  [[ $skip == *$'\n'"$name"$'\n'* ]]
}

link() {
  local src=$1 dest=$2
  if unwanted "$src"; then
    [[ -L $dest && $(readlink "$dest") == "$src" ]] && $dry unlink "$dest"
    return
  fi
  [[ $dest -ef $src ]] && return
  if [[ -L $dest ]] && ours "$(readlink "$dest")"; then
    :
  elif [[ -e $dest || -L $dest ]]; then
    echo "skipped, already exists: $dest" >&2
    skipped=1
    return
  fi
  [[ -d ${dest%/*} ]] || $dry mkdir -p "${dest%/*}"
  $dry ln -sfn "$src" "$dest"
}

# Remove links to files that are gone from the repo or from opt
while IFS= read -r -d '' dead; do
  ours "$(readlink "$dead")" && $dry unlink "$dead"
done < <(find "$HOME" -maxdepth 1 -xtype l -print0
         find "$HOME/.config" "$BIN" "$HOME/.local/share/applications" -xtype l -print0 2>/dev/null)

for file in "$DOTS"/scripts/* "$OPT"/*/bin/*; do
  [[ -f $file && -x $file ]] && link "$file" "$BIN/${file##*/}"
done

# Files are linked one by one, so what programs write next to them stays out of the repo
for dir in "$DOTS"/configs/* "$OPT"/*; do
  for root in "$dir"/dot-*; do
    while IFS= read -r -d '' file; do
      path=/${file#"$dir"/}
      link "$file" "$HOME${path//\/dot-//.}"
    done < <(find "$root" -type f -print0)
  done
done

exit $skipped
