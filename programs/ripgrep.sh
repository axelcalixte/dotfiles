v=$(latest BurntSushi/ripgrep)
d=ripgrep-$v-x86_64-unknown-linux-musl
fetch ripgrep "$v" "https://github.com/BurntSushi/ripgrep/releases/download/$v/$d.tar.gz" rg
