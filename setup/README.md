# Setup

Things to apply to a new machine. Run each one by hand, `install.sh` never does.
They are safe to run again.

    ./setup/gnome.sh      # settings of gnome.ini, and extensions
    ./setup/fonts.sh      # CommitMono and the Nerd Fonts symbols
    ./setup/node.sh       # Node, pnpm and npm tools, needs fnm from install.sh
    ./setup/ansible.sh    # needs uv from install.sh
    ./setup/distrobox.sh  # only if Toolbx is not enough, for the Containerfile
    ./setup/claude.sh     # Claude Code
    ./setup/flatpaks.sh   # apps of flatpaks.txt
    ./setup/appimages.sh  # apps of appimages.txt, needs Gear Lever from flatpaks.sh
    ./setup/syncthing.sh  # in a container, syncs ~/Sync
    ./setup/keyd.sh       # keyboard remapping, only for the user who runs it, needs sudo
    ./setup/udev.sh       # needs sudo, home only
    ./setup/tailscale.sh  # needs sudo, home only

`./status.sh`, at the root of the repo, shows which ones are applied. A new script needs
its own check there.

`gnome.ini` only goes one way: changes made in Settings are not written back to it.
