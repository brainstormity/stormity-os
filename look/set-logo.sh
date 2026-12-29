#!/bin/sh
# Shows our logo in Settings > About, through Debian's own switch for vendor logos. Undo: sh set-logo.sh --undo
set -eu
cd "$(dirname "$0")"
D=/usr/local/share/surface-look/vendor
if [ "${1:-}" = --undo ]; then sudo update-alternatives --remove vendor-logos "$D/logos"; echo UNDONE; exit 0; fi
sudo install -d "$D/logos"
for f in /usr/share/desktop-base/debian-logos/*; do sudo ln -sfn "$f" "$D/logos/"; done
{ printf '<svg xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink" width="128" height="128" viewBox="0 0 512 512"><image width="512" height="512" xlink:href="data:image/png;base64,'
  base64 -w0 art/logo.png; printf '"/></svg>\n'; } | sudo tee "$D/logo.svg" >/dev/null
# the same list of links as Debian's own entry, with ours for the scalable logo
set -- $(update-alternatives --query vendor-logos | awk -v ours="$D/logo.svg" '
  /^$/ {b=1; next}
  /^Alternative:/ {alt=$2}
  !b && /^ / {link[$1]=$2; n[++c]=$1}
  b && /^ / && alt ~ /debian-logos$/ {t[$1]=$2}
  END {for (i=1; i<=c; i++) if (n[i] in t) print "--slave", link[n[i]], n[i], (n[i]=="emblem-vendor-scalable" ? ours : t[n[i]])}')
[ $# -gt 0 ] || { echo "no links found"; exit 1; }
sudo update-alternatives --install /usr/share/images/vendor-logos vendor-logos "$D/logos" 90 "$@"
echo LOGO-DONE
