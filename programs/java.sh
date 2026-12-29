# Eclipse Temurin JDK. Change the major version here.
major=25
url=$(curl -fsSI -o /dev/null -w '%{redirect_url}' \
  "https://api.adoptium.net/v3/binary/latest/$major/ga/linux/x64/jdk/hotspot/normal/eclipse")
v=${url%/*} v=${v##*/} v=${v//%2B/+}
fetch java "$v" "$url"
