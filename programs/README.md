# Programs

One script per program, run through `install.sh` at the root of the repo to
install or upgrade. They need bash, curl, tar and unzip, and never sudo.

    ./install.sh          # everything
    ./install.sh nnn fd   # only these

Each script only fills `~/.local/opt/<name>`:

- `bin/` has the commands, which `link.sh` links into `~/.local/bin`
- `dot-*` has anything else that belongs in the home folder, named as in `configs/`

`fetch` and `latest`, used by most scripts, are in `lib.sh`.
To remove a program from one computer, add it to `skip.txt` (see `.gitignore`), run
`./link.sh`, and delete its folder in `~/.local/opt` to free the space.
