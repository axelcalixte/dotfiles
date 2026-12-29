#!/usr/bin/env bash
# ./install.sh          install or update every program, then link everything
# ./install.sh nnn fd   only these programs, then link everything
cd "$(dirname "$0")" || exit 1
(( $# )) || set -- $(basename -s .sh programs/*.sh)

failed=()
for program; do
  bash -c 'source ./lib.sh; source "./programs/$1.sh"' _ "$program" || failed+=("$program")
done

./link.sh
status=$?

if (( ${#failed[@]} )); then
  echo "failed: ${failed[*]}" >&2
  exit 1
fi
exit $status
