v=$(latest cli/cli)
fetch gh "$v" "https://github.com/cli/cli/releases/download/$v/gh_${v#v}_linux_amd64.tar.gz"
