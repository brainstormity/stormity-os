#!/bin/sh
# Adds an optional PIN to the login screen (greetd) and the lock screen (phosh). Contains no PIN: set it with "surface-pin".
# Undo: sh install.sh --undo (removes the stored PIN as well)
set -eu
cd "$(dirname "$0")"
R=${ROOT:-}; SUDO=${SUDO-sudo}                     # ROOT and SUDO are only for testing in a copy
B=$R/var/backups/surface-pin
if [ "${1:-}" = --undo ]; then
  $SUDO cp -p "$B/greetd" "$R/etc/pam.d/greetd"; $SUDO rm -f "$R/etc/pam.d/phosh"
  [ -n "$R" ] || sudo systemctl disable --now surface-pin.socket
  $SUDO rm -rf "$R/var/lib/surface-pin"
  $SUDO rm -f "$R/etc/systemd/system/surface-pin.socket" "$R/etc/systemd/system/surface-pin@.service" "$R/usr/local/bin/surface-pin" "$R/usr/local/share/applications/surface-pin.desktop"
  echo UNDONE; exit 0
fi
$SUDO install -d "$B" "$R/usr/local/bin" "$R/usr/local/share/applications"; $SUDO install -d -m 700 "$R/var/lib/surface-pin"
$SUDO install -m 755 surface-pin "$R/usr/local/bin/"
$SUDO install -m 644 surface-pin.socket surface-pin@.service "$R/etc/systemd/system/"
$SUDO install -m 644 surface-pin.desktop "$R/usr/local/share/applications/"
[ -n "$R" ] || { sudo systemctl daemon-reload; sudo systemctl enable --now surface-pin.socket; }
# Right PIN: logged in. Anything else, also a fault in the PIN check: go on to the account password as before.
L='auth	[success=done default=ignore]	pam_exec.so quiet expose_authtok /usr/local/bin/surface-pin pam'
T=$(mktemp)
if ! grep -q surface-pin "$R/etc/pam.d/greetd"; then
  $SUDO cp -p "$R/etc/pam.d/greetd" "$B/greetd"
  { echo '#%PAM-1.0'; echo "$L"; grep -v '^#%PAM' "$R/etc/pam.d/greetd"; } > "$T"; $SUDO install -m 644 "$T" "$R/etc/pam.d/greetd"
fi
printf '#%%PAM-1.0\n%s\n@include common-auth\n@include common-account\n@include common-password\n@include common-session\n' "$L" > "$T"
$SUDO install -m 644 "$T" "$R/etc/pam.d/phosh"; rm "$T"
echo PIN-READY
