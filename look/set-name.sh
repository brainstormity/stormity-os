#!/bin/sh
# Shows the system under the name in name.conf. Run on the Surface:  sh set-name.sh   (undo:  sh set-name.sh --undo)
# ID=debian and the version fields stay, so apt and other tools keep working.
set -eu
cd "$(dirname "$0")"; . ./name.conf
export PATH=$PATH:/usr/sbin:/sbin LC_ALL=C
B=/var/backups/surface-look
if [ "${1:-}" = --undo ]; then
  if [ -e /etc/os-release.debian ] || [ -L /etc/os-release.debian ]; then
    sudo rm -f /etc/os-release; sudo dpkg-divert --local --rename --remove /etc/os-release
  fi
  sudo cp -p $B/issue /etc/issue; sudo cp -p $B/issue.net /etc/issue.net
  sudo rm -f /etc/default/grub.d/name.cfg; sudo update-grub
  echo UNDONE; exit 0
fi
sudo install -d $B
for f in issue issue.net; do [ -e $B/$f ] || sudo cp -p /etc/$f $B/$f; done
# Divert the packaged link so a Debian update cannot overwrite our file
dpkg-divert --list /etc/os-release | grep -q . || sudo dpkg-divert --local --rename --divert /etc/os-release.debian --add /etc/os-release
sed -e "s/^NAME=.*/NAME=\"$OS_NAME\"/" -e "s/^PRETTY_NAME=.*/PRETTY_NAME=\"$OS_NAME\"/" /usr/lib/os-release > /tmp/os-release.$$
sudo install -m 644 /tmp/os-release.$$ /etc/os-release; rm /tmp/os-release.$$
if [ -e /usr/share/icons/hicolor/512x512/apps/surface-look-logo.png ]; then echo LOGO=surface-look-logo | sudo tee -a /etc/os-release >/dev/null; fi
printf '%s \\n \\l\n\n' "$OS_NAME" | sudo tee /etc/issue >/dev/null
echo "$OS_NAME" | sudo tee /etc/issue.net >/dev/null
sudo tee /etc/default/grub.d/name.cfg >/dev/null <<C
# Only the menu text uses our name. Debian's bootloader updates must still see "Debian",
# otherwise they skip updating the EFI files.
case "\$0" in *grub-mkconfig) GRUB_DISTRIBUTOR="$OS_NAME" ;; *) GRUB_DISTRIBUTOR="Debian" ;; esac
# Menu hidden; press Esc in the first 2 seconds to open it
GRUB_TIMEOUT_STYLE=hidden
C
sudo update-grub
echo NAMED
