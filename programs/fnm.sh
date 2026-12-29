# Node version manager. setup/node.sh uses it to install Node.
v=$(latest Schniz/fnm)
fetch fnm "$v" "https://github.com/Schniz/fnm/releases/download/$v/fnm-linux.zip" fnm
