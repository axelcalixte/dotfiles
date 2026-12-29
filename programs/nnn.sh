v=$(latest jarun/nnn)
fetch nnn "$v" "https://github.com/jarun/nnn/releases/download/$v/nnn-static-${v#v}.x86_64.tar.gz" nnn-static=nnn

# Upstream plugins, same version as nnn. My own would go in configs/nnn.
plugins="$DIR/dot-config/nnn/plugins"
mkdir -p "$plugins"
for plugin in preview-tui; do
  [[ -x $plugins/$plugin ]] && continue
  curl -fsSL "https://raw.githubusercontent.com/jarun/nnn/$v/plugins/$plugin" -o "$plugins/$plugin"
  chmod +x "$plugins/$plugin"
done
