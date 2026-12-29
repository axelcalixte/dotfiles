# Dots

My personal setup, in plain bash. Everything goes in the home folder, without
sudo unless noted.

| Folder | What happens | Result |
|---|---|---|
| [programs/](programs/README.md) | downloaded by `install.sh` | `~/.local/opt/<name>`, commands in `~/.local/bin` |
| [configs/](configs/README.md) | linked by `link.sh` | `~/` and `~/.config` |
| [scripts/](scripts/README.md) | linked by `link.sh` | `~/.local/bin` |
| [setup/](setup/README.md) | run by hand, one by one | fonts, Node, GNOME settings, Flatpaks... |

## New computer

    git clone https://github.com/axelcalixte/dotfiles ~/.dots
    cd ~/.dots
    ./link.sh -n      # what would be linked, and what is in the way
    ./install.sh      # programs, then links

Existing files are never overwritten: delete the ones it reports, and run
`./link.sh` again. Delete `~/.bash_profile` too. Then log out and in, and run
what this computer needs from `setup/`.

## Update

    ./status.sh           # what this computer has, and what it is missing
    ./install.sh          # every program, or only some: ./install.sh nnn fd
    ./setup/node.sh       # the scripts of setup/ update with a new run

`status.sh` also lists what is only on this computer and could be added to the repo.
`ignore.txt` has what it must not suggest.

To leave something out on one computer, list it in `skip.txt`: see `.gitignore`.

`Containerfile` and `rsync-filters.txt` are kept as references.
