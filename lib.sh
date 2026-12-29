# Shared by every programs/*.sh, loaded by install.sh. Needs curl, tar and unzip.
set -euo pipefail

OPT="$HOME/.local/opt"
mkdir -p "$OPT"

# latest owner/repo -> tag of the newest GitHub release
latest() {
  local url
  url=$(curl -fsSLI -o /dev/null -w '%{url_effective}' "https://github.com/$1/releases/latest")
  echo "${url##*/}"
}

# fetch name version url [file=command]...
#
# Downloads url into ~/.local/opt/name, replacing the previous version, so that
# its commands are in ~/.local/opt/name/bin. link.sh does the rest.
# Archives that already have a bin/ need nothing more. For the others, name the
# files to move there, as file=command to rename them.
# A url that is not an archive is saved as bin/name.
# The folder is left in $DIR for scripts that add something to it.
fetch() {
  local name=$1 version=$2 url=$3 tmp new item file command
  shift 3
  DIR="$OPT/$name"

  if [[ -f $DIR/.version && $(< "$DIR/.version") == "$version" ]]; then
    echo "$name $version"
    return
  fi

  tmp=$(mktemp -d "$OPT/.tmp.XXXXXX")
  trap "rm -rf '$tmp'" EXIT
  new="$tmp/new"
  mkdir "$new"
  curl -fsSL "$url" -o "$tmp/download"
  case $url in
    *.zip) unzip -q "$tmp/download" -d "$new" ;;
    *.tar.* | *.tgz | *.txz) tar xf "$tmp/download" -C "$new" ;;
    *) install -Dm755 "$tmp/download" "$new/bin/$name" ;;
  esac

  # Drop the outer folder most archives have
  local entries=("$new"/*)
  if (( ${#entries[@]} == 1 )) && [[ -d ${entries[0]} && ${entries[0]} != */bin ]]; then
    new=${entries[0]}
  fi

  for item; do
    file=${item%%=*} command=${item##*=}
    [[ -f $new/$file ]] || { echo "$name: no $file in $url" >&2; exit 1; }
    mkdir -p "$new/bin"
    chmod +x "$new/$file"
    mv "$new/$file" "$new/bin/${command##*/}"
  done
  [[ -d $new/bin ]] || { echo "$name: no bin/ in $url" >&2; exit 1; }

  echo "$version" > "$new/.version"
  [[ ! -e $DIR ]] || mv "$DIR" "$tmp/old"
  mv "$new" "$DIR"
  echo "$name $version (new)"
}
