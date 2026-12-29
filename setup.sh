#!/bin/sh
# Surface Pro 3 tablet setup for a minimal Debian 13 install.
# Run on the Surface as a user with sudo:  sh setup.sh
# Safe to run again. Moving Wi-Fi to NetworkManager is a separate step afterwards (see README.md).
set -eu
export PATH=$PATH:/usr/sbin:/sbin LC_ALL=C DEBIAN_FRONTEND=noninteractive

PKGS="phosh-core phosh-tablet phosh-osk-stub greetd phrog firefox-esr gnome-console nautilus
 pipewire-audio wireplumber libspa-0.2-bluetooth iio-sensor-proxy upower
 xdg-desktop-portal-phosh xdg-desktop-portal-gtk libinput-tools alsa-utils grim
 fonts-noto-core i965-va-driver power-profiles-daemon rfkill dconf-cli rtkit fonts-montserrat"
sudo apt-get install -y --no-install-recommends $PKGS

put() { sudo install -d "$(dirname "$1")"; sudo tee "$1" >/dev/null; }

# Screen: 2160x1440 at 12 inches, exact 2x scale, for the login screen and the session
for f in /etc/phosh/phoc.ini /etc/phrog/phoc.ini; do put $f <<'C'
[core]
xwayland=false

[output:eDP-1]
scale = 2
C
done

# System-wide defaults, also used by the login screen
put /etc/dconf/profile/user <<'C'
user-db:user
system-db:local
C
put /etc/dconf/db/local.d/10-surface <<'C'
[org/gnome/desktop/a11y/applications]
screen-keyboard-enabled=true

[sm/puri/phosh/osk]
ignore-hw-keyboards=true

[sm/puri/phosh]
app-filter-mode=@as []
favorites=['firefox-esr.desktop', 'org.gnome.Nautilus.desktop', 'org.gnome.Console.desktop', 'org.gnome.Settings.desktop']

[sm/puri/phoc]
auto-maximize=true

[org/gnome/settings-daemon/peripherals/touchscreen]
orientation-lock=false

[org/gnome/settings-daemon/plugins/power]
sleep-inactive-ac-type='nothing'

[org/gnome/desktop/interface]
enable-animations=true
C
# Phosh stores its own 'off' value for the login screen, so lock these on.
# auto-maximize: apps always fill the screen, also while a USB keyboard is attached
put /etc/dconf/db/local.d/locks/surface <<'C'
/org/gnome/desktop/a11y/applications/screen-keyboard-enabled
/sm/puri/phosh/osk/ignore-hw-keyboards
/sm/puri/phoc/auto-maximize
C
sudo dconf update

# Firefox: no telemetry, studies or first-run pages
put /etc/firefox/policies/policies.json <<'C'
{"policies": {"DisableTelemetry": true, "DisableFirefoxStudies": true,
 "DontCheckDefaultBrowser": true, "OverrideFirstRunPage": "", "OverridePostUpdatePage": "",
 "DisablePocket": true, "UserMessaging": {"ExtensionRecommendations": false, "FeatureRecommendations": false, "SkipOnboarding": true}}}
C

# Calendar alarm helper is not needed (saves about 60 MB of memory)
A=/etc/xdg/autostart/org.gnome.Evolution-alarm-notify.desktop
if [ -f $A ] && ! grep -q '^Hidden=true' $A; then sudo sed -i '/^\[Desktop Entry\]/a Hidden=true' $A; fi

# Start the touch login screen at boot (still asks for the password)
sudo systemctl enable greetd.service
sudo systemctl set-default graphical.target

# Faster start: do not hold the boot for the network, short boot menu
sudo systemctl disable NetworkManager-wait-online.service
put /etc/default/grub.d/surface.cfg <<'C'
GRUB_TIMEOUT=2
C
sudo update-grub
echo SETUP-DONE
