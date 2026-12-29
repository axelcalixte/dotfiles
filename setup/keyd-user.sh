#!/usr/bin/env bash
# keyd works for the whole computer. This runs it only while the given user's
# session is on screen: not on the login screen, nor for other accounts.
# Started by keyd-user@.service.
set -uo pipefail
user=$1

update() {
  local session
  session=$(loginctl show-seat seat0 -P ActiveSession)
  if [[ -n $session && $(loginctl show-session "$session" -P Name) == "$user" ]]; then
    systemctl start keyd
  else
    systemctl stop keyd
  fi
}

busctl monitor --match="type='signal',path='/org/freedesktop/login1/seat/seat0',member='PropertiesChanged'" 2>&1 |
  while read -r line; do
    case $line in
      Monitoring* | *ActiveSession*) update ;;
    esac
  done
