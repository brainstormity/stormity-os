#!/bin/sh
# Plain app names and no technical launchers. Undo:  sh simple-apps.sh --undo
# Works through copies in /usr/local, so the packaged files stay untouched. Hidden tools still run from the terminal.
set -eu
S=/usr/share/applications; L=/usr/local/share/applications
if [ "${1:-}" = --undo ]; then sudo rm -f $L/vim.desktop $L/firefox-esr.desktop $L/org.gnome.Console.desktop; echo UNDONE; exit 0; fi
sudo install -d $L
if [ -f $S/vim.desktop ]; then sed '/^\[Desktop Entry\]/a NoDisplay=true' $S/vim.desktop | sudo tee $L/vim.desktop >/dev/null; fi
rename() { sed -e "0,/^Name=/s/^Name=.*/Name=$2/" -e '/^Name\[/d' "$S/$1" | sudo tee "$L/$1" >/dev/null; }
rename firefox-esr.desktop Firefox
rename org.gnome.Console.desktop Terminal
echo SIMPLE-APPS-DONE
