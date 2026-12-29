#!/bin/sh
# Makes Power Off work from the power button's menu on the lock and login screens. Takes effect at the next restart.
# Undo: sh install.sh --undo
set -eu
cd "$(dirname "$0")"
D=/etc/systemd/user/mobi.phosh.Shell.service.d; A=/usr/local/share/applications/mobi.phosh.Phrog.desktop; L=/usr/local/lib/surface-power-off.so
if [ "${1:-}" = --undo ]; then
  [ ! -e /etc/systemd/system/surface-power-check.service ] || sudo systemctl disable surface-power-check.service
  sudo rm -f "$D/surface-power-off.conf" "$A" "$L" /usr/local/libexec/surface-power-check /etc/systemd/system/surface-power-check.service
  [ ! -d "$D" ] || sudo rmdir --ignore-fail-on-non-empty "$D"
  echo UNDONE; exit 0
fi
command -v tcc >/dev/null || sudo apt-get install -y --no-install-recommends tcc >/dev/null
sudo install -d "$D" /usr/local/lib /usr/local/libexec /usr/local/share/applications
T=$(mktemp -d); tcc -shared -nostdlib -o "$T/p.so" power-off.c; sudo install -m 644 "$T/p.so" "$L"
printf '[Service]\nEnvironment=LD_PRELOAD=%s\n' "$L" > "$T/c"; sudo install -m 644 "$T/c" "$D/surface-power-off.conf"            # lock screen
sed "s#^Exec=phrog\$#Exec=env LD_PRELOAD=$L phrog#" /usr/share/applications/mobi.phosh.Phrog.desktop > "$T/d"; sudo install -m 644 "$T/d" "$A"   # login screen
rm -r "$T"
sudo install -m 755 surface-power-check /usr/local/libexec/; sudo install -m 644 surface-power-check.service /etc/systemd/system/
sudo systemctl daemon-reload; sudo systemctl enable surface-power-check.service
echo POWER-OFF-READY
