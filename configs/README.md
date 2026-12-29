# Configs

One folder per program, linked into the home folder by `link.sh`.
`dot-` stands for a leading dot: `kitty/dot-config/kitty/kitty.conf` becomes
`~/.config/kitty/kitty.conf`.

All environment variables are in `environment/dot-profile`.
Functions and shell setup are in `bash/dot-bashrc`.

Delete the `~/.bash_profile` Fedora creates: while it exists, bash ignores `.profile`.

`git/` has my personal email. On a computer that needs another one, create the
file first, or git writes into this repo:

    touch ~/.gitconfig
    git config --global user.email me@work.example
