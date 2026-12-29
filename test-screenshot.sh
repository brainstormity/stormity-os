# sudo sh test-screenshot.sh OUT : screenshot of whichever phosh/phrog session is running
P=$(pgrep -x phosh || pgrep -x phrog || pgrep -f /usr/libexec/phosh | head -1); U=$(ps -o uid= -p $P | tr -d ' ')
E=$(tr '\0' '\n' < /proc/$P/environ | grep -E '^(WAYLAND_DISPLAY|XDG_RUNTIME_DIR|DBUS_SESSION_BUS_ADDRESS)=')
sudo -u "#$U" env $E grim -s 1 - > "$1"
