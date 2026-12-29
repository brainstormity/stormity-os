#!/bin/sh
# Tap an empty area to close the on-screen keyboard. Run after look/set-keyboard.sh. Undo: sh install.sh --undo, then set-keyboard.sh
set -eu
cd "$(dirname "$0")"
if [ "${1:-}" = --undo ]; then
  sudo systemctl disable --now surface-tapwatch.service
  sudo rm -f /etc/systemd/system/surface-tapwatch.service /usr/local/libexec/surface-tapwatch /usr/local/libexec/surface-keyboard /usr/local/lib/surface-quick-open.so
  sudo sed -i 's#/usr/local/libexec/surface-keyboard#/usr/bin/phosh-osk-stub#' /usr/local/share/applications/sm.puri.OSK0.desktop
  echo UNDONE; exit 0
fi
sudo install -d /usr/local/libexec /usr/local/lib
command -v tcc >/dev/null || sudo apt-get install -y --no-install-recommends tcc >/dev/null   # a very small C compiler
T=$(mktemp -d); tcc -shared -nostdlib -o "$T/q.so" quick-open.c && sudo install -m 644 "$T/q.so" /usr/local/lib/surface-quick-open.so; rm -r "$T"
sudo install -m 755 surface-tapwatch surface-keyboard /usr/local/libexec/
sudo install -m 644 surface-tapwatch.service /etc/systemd/system/
sudo systemctl daemon-reload; sudo systemctl enable surface-tapwatch.service; sudo systemctl restart surface-tapwatch.service
sudo sed -i 's#/usr/bin/phosh-osk-stub#/usr/local/libexec/surface-keyboard#' /usr/local/share/applications/sm.puri.OSK0.desktop
echo CLOSE-DONE
