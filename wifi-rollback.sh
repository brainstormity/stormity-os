#!/bin/sh
# restore the original ifupdown Wi-Fi setup, saved as /root/interfaces.orig before wifi-migrate.py was run
I=$(awk '$1=="iface"{i=$2} $1=="wpa-ssid"{print i; exit}' /root/interfaces.orig)
[ -n "$I" ] || { echo "no Wi-Fi interface in /root/interfaces.orig"; exit 1; }
nmcli con down tablet-wifi 2>/dev/null
rm -f /etc/NetworkManager/system-connections/tablet-wifi.nmconnection
cp -p /root/interfaces.orig /etc/network/interfaces
systemctl restart NetworkManager; sleep 3
ifdown --force "$I"; ifup --force "$I"
logger -t wifi-rollback "restored ifupdown setup"
