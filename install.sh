#!/usr/bin/env bash
# ./install.sh          install or update every program, then link everything
# ./install.sh nnn fd   only these programs, then link everything
# What is in skip.txt is left out: see .gitignore.
cd "$(dirname "$0")" || exit 1
(( $# )) || set -- $(basename -s .sh programs/*.sh)

failed=()
for program; do
  if grep -qxF "programs/$program" skip.txt 2>/dev/null; then
    echo "$program: skipped, it is in skip.txt"
    continue
  fi
  bash -c 'source ./lib.sh; source "./programs/$1.sh"' _ "$program" || failed+=("$program")
done

./link.sh
status=$?

if (( ${#failed[@]} )); then
  echo "failed: ${failed[*]}" >&2
  exit 1
fi
exit $status
