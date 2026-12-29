#!/bin/sh
# Turns off background helpers this tablet has no use for. Undo: sh lean.sh --undo   Log out and in to see it.
#   Wwan: cellular modem   Smartcard: card readers   PrintNotifications: printer pop-ups
#   UsbProtection: needs a tool that is not installed   Sharing: file and media sharing   gvfs-goa: cloud drives in Files
set -eu
U="org.gnome.SettingsDaemon.Wwan.service org.gnome.SettingsDaemon.Smartcard.service org.gnome.SettingsDaemon.PrintNotifications.service
 org.gnome.SettingsDaemon.UsbProtection.service org.gnome.SettingsDaemon.Sharing.service gvfs-goa-volume-monitor.service"
if [ "${1:-}" = --undo ]; then sudo systemctl --global unmask $U; echo UNDONE; else sudo systemctl --global mask $U; echo LEAN-DONE; fi
