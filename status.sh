#!/usr/bin/env bash
# ./status.sh       what this computer has from the repo, and what it is missing
# ./status.sh -m    only what is missing
#
# Changes nothing, no sudo. Looks at the computer itself, not at what was run.
# Exits with 1 if something is missing.
#
# The last part lists what this computer has and the repo does not. To stop seeing
# something, add it to ignore.txt. Check for passwords before adding a config.
# What this computer does not want from the repo goes in skip.txt: see .gitignore.
#
# programs/, configs/ and scripts/ are found by themselves. A new script in setup/
# needs a check_<name> function here, or it is listed with a "?". A check prints
# what is missing, one per line, and nothing when all is well.
set -uo pipefail
cd "$(dirname "$0")" || exit 1

OPT="$HOME/.local/opt"
only_missing='' missing=0
[[ ${1:-} == -m ]] && only_missing=1
if [[ -t 1 ]]; then green=$'\e[32m' red=$'\e[31m' yellow=$'\e[33m' bold=$'\e[1m' off=$'\e[0m'
else green='' red='' yellow='' bold='' off=''; fi

section=''
title() { section=$1; }
say() {
  [[ $section ]] && printf '\n%s%s%s\n' "$bold" "$section" "$off"
  section=''
  printf '  %s%s%s %-12s %s\n' "$1" "$2" "$off" "$3" "${4:-}"
}
ok() { [[ $only_missing ]] || say "$green" ✓ "$@"; }
no() { say "$red" ✗ "$@"; missing=1; }
unsure() { say "$yellow" '?' "$@"; }
skip() { [[ $only_missing ]] || say "$yellow" - "$1" "skipped"; }
skipped() { grep -qxF -- "$1" skip.txt 2>/dev/null; }
details() {
  local lines max=${2:-10}
  mapfile -t lines <<< "${1//"$HOME"/\~}"
  printf '      %s\n' "${lines[@]:0:max}"
  (( ${#lines[@]} > max )) && echo "      ... and $(( ${#lines[@]} - max )) more"
}

has() { command -v "$1" >/dev/null || echo "${2:-$1} is not installed"; }
same() { cmp -s "$1" "$2" || echo "$2 is missing or differs from $1"; }
active() { systemctl "$@" --quiet || echo "${*: -1} is not running"; }
listed() { grep -v -e '^#' -e '^$' "$1"; }

check_ansible() { has ansible; }
check_claude() { has claude; }
check_distrobox() { has distrobox; }

check_node() {
  [[ -e $HOME/.local/share/fnm/aliases/default ]] || echo "no default version of Node"
  has pnpm
}

check_fonts() {
  local commit nerd font
  eval "$(grep -E '^commit=[0-9.]+ nerd=[0-9.]+$' setup/fonts.sh)"
  for font in "CommitMono-$commit" "NerdFontsSymbols-$nerd"; do
    [[ -d $HOME/.local/share/fonts/$font ]] || echo "$font"
  done
}

check_flatpaks() {
  has flatpak | grep . && return
  comm -23 <(listed setup/flatpaks.txt | sort) <(flatpak list --user --app --columns=application | sort)
}

check_appimages() {
  local line
  while IFS= read -r line; do
    grep -qsF "Name=${line%% = *}" "$HOME"/.local/share/applications/*.desktop || echo "${line%% = *}"
  done < <(listed setup/appimages.txt)
}

check_gnome() {
  local line section='' extension
  has dconf | grep . && return
  while IFS= read -r line; do
    case $line in
      '#'* | '') ;;
      '['*']') section=${line:1:-1} ;;
      *=*) [[ $(dconf read "/$section/${line%%=*}") == "${line#*=}" ]] || echo "$section/${line%%=*}" ;;
    esac
  done < setup/gnome.ini
  for extension in $(sed -n 's/^for extension in \(.*\); do$/\1/p' setup/gnome.sh); do
    gnome-extensions list --enabled 2>/dev/null | grep -qxF "$extension" || echo "$extension"
  done
}

check_keyd() {
  has keyd | grep . && return
  same setup/keyd.conf /etc/keyd/default.conf
  same setup/keyd.quirks /etc/libinput/local-overrides.quirks
  same setup/keyd-user.sh /usr/local/bin/keyd-user
  same setup/keyd-user@.service /etc/systemd/system/keyd-user@.service
  active is-active "keyd-user@$USER"
}

check_syncthing() {
  same setup/syncthing.container "$HOME/.config/containers/systemd/syncthing.container"
  active --user is-active syncthing
}

check_tailscale() {
  same setup/tailscale.container /etc/containers/systemd/tailscale.container
  active is-active tailscale
}

check_udev() {
  local rule
  for rule in $(sed -n 's/^rule \([^ ]*\) .*/\1/p' setup/udev.sh); do
    [[ -f /etc/udev/rules.d/$rule.rules ]] || echo "$rule.rules"
  done
}

# new_<kind> prints what this computer has, one per line, and the repo does not
new_flatpaks() {
  command -v flatpak >/dev/null || return
  comm -13 <(listed setup/flatpaks.txt | sort) \
    <(flatpak list --app --columns=application,origin | awk -F '\t' '$2 != "fedora" { print $1 }' | sort -u)
}

new_appimages() {
  local app name line known
  for app in "$HOME"/AppImages/*; do
    [[ -f $app ]] || continue
    name=$(grep -lsF "$app" "$HOME"/.local/share/applications/*.desktop | head -1 | xargs -r -d '\n' grep -m1 '^Name=')
    name=${name#Name=} known=''
    while IFS= read -r line; do
      [[ ${name:-${app##*/}} == "${line%% = *}"* ]] && known=1
    done < <(listed setup/appimages.txt)
    [[ $known ]] || echo "${name:-${app##*/}}"
  done
}

commands() {
  local kind=$1 file name target start
  for file in "$HOME"/.local/bin/* /usr/local/bin/*; do
    [[ -f $file && -x $file ]] || continue
    name=${file##*/} target=$(readlink "$file")
    [[ $target == "$PWD"/* || $target == "$OPT"/* || -f setup/${name%.sh}.sh ]] && continue
    if [[ $target == */uv/tools/* ]]; then
      name=${target#*/uv/tools/} name=${name%%/*}
      [[ -f setup/$name.sh ]] && continue
    fi
    start=''
    [[ $target ]] || IFS= read -r -n 2 start < "$file" 2>/dev/null
    if [[ $start == '#!' ]]; then [[ $kind == scripts ]]; else [[ $kind == programs ]]; fi && echo "$name"
  done | sort -u
}
new_programs() { commands programs; }
new_scripts() { commands scripts; }

new_packages() {
  local name
  command -v rpm-ostree >/dev/null && command -v jq >/dev/null || return
  for name in $(rpm-ostree status --json | jq -r '.deployments[0]["requested-packages"][]?'); do
    [[ -f setup/$name.sh ]] || echo "$name"
  done
}

new_node() {
  local name
  command -v pnpm >/dev/null || return
  pnpm ls -g --depth 0 --parseable 2>/dev/null | sed -n 's|.*/node_modules/||p' | while IFS= read -r name; do
    grep -qwF -- "$name" setup/node.sh || echo "$name"
  done
}

new_configs() {
  local path name files
  for path in "$HOME"/.config/*; do
    name=${path##*/}
    compgen -G "configs/*/dot-config/$name" >/dev/null && continue
    compgen -G "$OPT/*/dot-config/$name" >/dev/null && continue
    files=$(find -L "$path" -type f -size +0 2>/dev/null | head -31 | wc -l)
    (( files > 0 && files <= 30 )) && echo "$name"
  done
}

new_services() {
  local file name
  for file in "$HOME"/.config/{systemd/user,containers/systemd,autostart}/* /etc/containers/systemd/* /etc/udev/rules.d/*; do
    name=${file##*/}
    [[ -f $file && ! -f setup/$name ]] || continue
    grep -qwF -- "rule ${name%.rules}" setup/udev.sh || echo "$name"
  done
}

new_extensions() {
  local path
  for path in "$HOME"/.local/share/gnome-shell/extensions/*/; do
    [[ -d $path ]] || continue
    grep -qF -- "$(basename "$path")" setup/gnome.sh || basename "$path"
  done
}

new_fonts() {
  local path
  for path in "$HOME"/.local/share/fonts/*; do
    [[ -e $path && ! ${path##*/} =~ ^(CommitMono|NerdFontsSymbols)- ]] && echo "${path##*/}"
  done
}

not_ignored() {
  local kind=$1 name pattern
  while IFS= read -r name; do
    while IFS= read -r pattern; do
      [[ $kind/$name == $pattern ]] && continue 2
    done < <(listed ignore.txt)
    echo "$name"
  done
}

title "repo"
if ! timeout 10 git fetch --quiet 2>/dev/null; then
  unsure "GitHub" "not reachable, compared with the last known version"
fi
behind=$(git log --format='%h %s' 'HEAD..@{upstream}')
ahead=$(git rev-list --count '@{upstream}..HEAD')
if [[ $behind ]]; then
  no "behind" "run: git pull"
  details "$behind"
else
  ok "up to date" "$(git log -1 --format='%h %s')"
fi
(( ahead )) && unsure "not pushed" "$ahead commit(s)"
[[ $(git status --porcelain) ]] && unsure "not committed" "$(git status --porcelain | wc -l) file(s)"

title "programs"
for script in programs/*.sh; do
  name=$(basename -s .sh "$script")
  if skipped "programs/$name"; then
    skip "$name"
  elif [[ -f $OPT/$name/.version ]]; then
    ok "$name" "$(< "$OPT/$name/.version")"
  else
    no "$name" "run: ./install.sh $name"
  fi
done
for dir in "$OPT"/*/; do
  name=$(basename "$dir")
  [[ -d $dir && ! -f programs/$name.sh ]] && unsure "$name" "installed, but no longer in the repo"
done

title "configs and scripts"
links=$(./link.sh -n 2>&1)
if [[ $links ]]; then
  no "links" "run: ./link.sh"
  details "$(sed -n -e 's/^skipped, //p' -e 's/^unlink /to remove: /p' \
    -e 's/^ln -sfn .* \([^ ]*\)$/not linked: \1/p' <<< "$links")"
else
  ok "links" "all in place"
fi

for path in scripts/* configs/*; do
  skipped "$path" && skip "$path"
done
while IFS= read -r name; do
  [[ -e $name || -f $name.sh ]] || unsure "skip.txt" "$name is not in the repo"
done < <(listed skip.txt 2>/dev/null)

title "setup"
for script in setup/*.sh; do
  name=$(basename -s .sh "$script")
  [[ -x $script && $name != keyd-user ]] || continue
  if skipped "setup/$name"; then
    skip "$name"
    continue
  fi
  if ! declare -F "check_$name" >/dev/null; then
    unsure "$name" "no check in status.sh"
    continue
  fi
  result=$("check_$name")
  if [[ $result ]]; then
    no "$name" "run: ./setup/$name.sh"
    details "$result"
  else
    ok "$name"
  fi
done

if [[ ! $only_missing ]]; then
  title "only on this computer"
  for kind in flatpaks appimages programs scripts packages node configs services extensions fonts; do
    result=$("new_$kind" | not_ignored "$kind")
    [[ $result ]] && unsure "$kind" && details "$result" 1000
  done
fi

[[ $only_missing && $missing == 0 ]] && echo "nothing is missing"
exit $missing
