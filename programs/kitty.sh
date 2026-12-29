v=$(latest kovidgoyal/kitty)
fetch kitty "$v" "https://github.com/kovidgoyal/kitty/releases/download/$v/kitty-${v#v}-x86_64.txz"

# Launcher for the GNOME app grid
mkdir -p "$DIR/dot-local/share/applications"
sed -e "s|^\(Try\)\?Exec=kitty|\1Exec=$DIR/bin/kitty|" \
  -e "s|^Icon=kitty|Icon=$DIR/share/icons/hicolor/256x256/apps/kitty.png|" \
  "$DIR/share/applications/kitty.desktop" > "$DIR/dot-local/share/applications/kitty.desktop"
