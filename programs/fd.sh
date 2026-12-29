v=$(latest sharkdp/fd)
d=fd-$v-x86_64-unknown-linux-musl
fetch fd "$v" "https://github.com/sharkdp/fd/releases/download/$v/$d.tar.gz" fd
