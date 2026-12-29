# Needs fzf and mpv (the Flatpak io.mpv.Mpv is detected). Update with this script, not ani-cli -U.
v=$(latest pystardust/ani-cli)
fetch ani-cli "$v" "https://raw.githubusercontent.com/pystardust/ani-cli/$v/ani-cli"
