#!/bin/sh
# Installs the Stormity keyboard: normal (the default) and split for thumbs, both also for the terminal.
# Undo:  sh set-keyboard.sh --undo      Takes effect at the next login.
# The installed keyboard (phosh-osk-stub) is not modified: GLib's resource overlay swaps in our layouts and colours.
# keyboard-close/install.sh must run after this: its surface-keyboard starts the keyboard and handles the switch key.
set -eu
cd "$(dirname "$0")"
D=/usr/local/share/surface-look/keyboard
if [ "${1:-}" = --undo ]; then
  sudo rm -f /usr/local/share/applications/sm.puri.OSK0.desktop
  sudo rm -f /etc/dconf/db/local.d/30-keyboard
  sudo dconf update; echo UNDONE; exit 0
fi
. ./theme.conf
T=$(mktemp -d)
for m in normal split; do
  gresource extract /usr/bin/phosh-osk-stub /mobi/phosh/osk-stub/stylesheet/common.css > "$T/$m.css"
  if [ $m = split ]; then BG="linear-gradient(to right, $BASE 50%, $PAPER 50%)"; RK=$KEY_LIGHT; RT=$BASE; RP=0.85; SIZE=120%
  else BG=$BASE; RK=$KEY; RT=$TEXT; RP=1.5; SIZE=130%; fi
  cat >> "$T/$m.css" <<C
/* generated from theme.conf */
pos-input-surface { background: $BG; }
pos-osk-widget { background: none; font-family: Montserrat, sans-serif; font-weight: 500; font-size: $SIZE; }
pos-key { border-radius: ${RADIUS}px; margin: 3px; box-shadow: none; }
pos-key, pos-key.l, pos-key.r, pos-key.sys, pos-key.toggle, pos-key.return, pos-key.gap, pos-key.gap.pressed { box-shadow: none; border: none; }
pos-key.l { background: $KEY; color: $TEXT; }
pos-key.r { background: $RK; color: $RT; }
pos-key.l:disabled { color: alpha($TEXT, 0.45); }
pos-key.r:disabled { color: alpha($RT, 0.5); }
pos-key.l.pressed { background: shade($KEY, 1.5); }
pos-key.r.pressed { background: shade($RK, $RP); }
pos-key.sys, pos-key.sys.pressed { background: $SYS; color: $TEXT; }
pos-key.toggle, pos-key.toggle.pressed { background: $BLUE; color: #FFFFFF; }
pos-key.return, pos-key.return.pressed { background: $ACCENT; color: $ON_ACCENT; }
pos-key.gap, pos-key.gap.pressed { background: none; }
pos-shortcuts-bar button { background: $KEY; color: $TEXT; border-radius: ${RADIUS}px; }
pos-shortcuts-bar button.toggle:checked { background: $BLUE; color: #FFFFFF; }
pos-char-popup { background: $BASE; border-radius: ${RADIUS}px; }
pos-char-popup button { background: $KEY; color: $TEXT; min-width: 52px; min-height: 48px; margin: 3px; font-size: 130%; border-radius: 10px; }
C
  sudo install -d "$D/$m"; sudo install -m 644 "keyboard/$m/us.json" "keyboard/$m/terminal.json" "$D/$m/"; sudo install -m 644 "$T/$m.css" "$D/$m/common.css"
done
sudo install -d /usr/local/share/icons/hicolor/scalable/actions /usr/local/share/applications
sudo install -m 644 keyboard/*.svg /usr/local/share/icons/hicolor/scalable/actions/
sudo tee /etc/dconf/db/local.d/30-keyboard >/dev/null <<'C'
[org/gnome/desktop/input-sources]
sources=[('xkb', 'us')]

[sm/puri/phosh/osk/terminal]
shortcuts=['Escape', '<ctrl>', '<alt>', '<ctrl>c', 'Left', 'Up', 'Down', 'Right', '<ctrl><shift>c', '<ctrl><shift>v']
C
sudo dconf update
sudo cp /usr/share/applications/sm.puri.OSK0.desktop /usr/local/share/applications/sm.puri.OSK0.desktop
echo KEYBOARD-DONE
