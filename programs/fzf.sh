v=$(latest junegunn/fzf)
fetch fzf "$v" "https://github.com/junegunn/fzf/releases/download/$v/fzf-${v#v}-linux_amd64.tar.gz" fzf
