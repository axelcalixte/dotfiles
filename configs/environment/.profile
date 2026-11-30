export LANG=fr_FR.utf8

export JAVA_HOME=/usr/lib/jvm/java-21-openjdk-amd64
export MOZ_ENABLE_WAYLAND=1
export NPM_CONFIG_USERCONFIG=${HOME}/.config/npm/npmrc
export NODE_REPL_HISTORY=${HOME}/.local/share/node_repl_history

export XDG_DATA_HOME=${HOME}/.local/share
export XDG_CONFIG_HOME=${HOME}/.config
export XDG_CACHE_HOME=${HOME}/.cache
# export XDG_DATA_DIRS=${XDG_DATA_DIRS}

export DENO_INSTALL_ROOT=${HOME}/.local/bin
# ${HOME}/.nix-profile/bin: in PATH
# ${HOME}/.nix-profile/share:

export PATH=${HOME}/.local/bin:${PATH}
export PATH=${XDG_DATA_HOME}/pnpm/bin:${PATH}
