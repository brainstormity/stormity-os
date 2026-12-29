#!/bin/sh
# usage: sh apply-theme.sh            apply theme.conf and art/ (run on the Surface, in this folder)
#        sh apply-theme.sh --preview DIR   only write the generated files to DIR
#        sh apply-theme.sh --undo     put back the look from before the first run
# Log out and in (or restart) to see all of it.
set -eu
cd "$(dirname "$0")"
B=/var/backups/surface-look/theme; ART=/usr/local/share/surface-look
G=/var/lib/greetd/.config   # the login screen's own settings
if [ "${1:-}" = --undo ]; then
  sudo rm -f /etc/dconf/db/local.d/20-look; sudo dconf update
  for v in 3 4; do for h in "$HOME/.config" "$G"; do
    n=$(echo "$h/gtk-$v.0/gtk.css" | tr / _)
    if sudo test -e "$B/$n"; then sudo cp -p "$B/$n" "$h/gtk-$v.0/gtk.css"; else sudo rm -f "$h/gtk-$v.0/gtk.css"; fi
  done; done
  echo UNDONE; exit 0
fi
. ./theme.conf
for c in "$BASE" "$SURFACE" "$KEY" "$KEY_LIGHT" "$PAPER" "$SYS" "$BLUE" "$TEXT" "$ACCENT" "$ON_ACCENT"; do
  echo "$c" | grep -qE '^#[0-9A-Fa-f]{6}$' || { echo "bad colour: $c"; exit 1; }
done
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
cat > "$T/gtk3.css" <<C
/* generated from theme.conf: shell, login screen and on-screen keyboard */
@define-color phosh_fg_color $TEXT;
@define-color phosh_bg_color $BASE;
@define-color phosh_notification_bg_color $SURFACE;
@define-color phosh_action_bg_color shade($SURFACE, 1.3);
@define-color phosh_button_bg_color $SURFACE;
@define-color phosh_button_hover_bg_color shade($SURFACE, 1.14);
@define-color phosh_button_active_bg_color shade($SURFACE, 1.5);
@define-color phosh_splash_bg_color $BASE;
@define-color phosh_splash_fg_color $TEXT;
@define-color theme_selected_bg_color $ACCENT;
@define-color theme_selected_fg_color $ON_ACCENT;
@define-color pos_bg_color $BASE;
@define-color pos_fg_color $TEXT;
@define-color pos_key_bg_color $KEY;
@define-color pos_key_fg_color $TEXT;
phosh-quick-setting { border-radius: ${RADIUS}px; }
C
cat > "$T/gtk4.css" <<C
/* generated from theme.conf: accent and a light warm tint, so light and dark apps both stay readable */
.background, .sidebar-pane, .view { background-image: linear-gradient(alpha($ACCENT, $TINT), alpha($ACCENT, $TINT)); }
tooltip { opacity: 0; } /* a touch screen has no hover, so these only get stuck */
.view .view, .sidebar-pane .view { background-image: none; }
:root { --accent-bg-color: $ACCENT; --accent-fg-color: $ON_ACCENT; }
C
{
  echo "[org/gnome/desktop/interface]"; echo "accent-color='$ACCENT_NAME'"; echo "font-name='$FONT'"
  [ -z "${ICONS:-}" ] || echo "icon-theme='$ICONS'"
  [ "$MODE" = light ] && echo "color-scheme='default'" || echo "color-scheme='prefer-dark'"
  if [ -n "$WALLPAPER" ]; then test -f "art/$WALLPAPER"
    printf "\n[org/gnome/desktop/background]\npicture-uri='file://%s'\npicture-uri-dark='file://%s'\npicture-options='zoom'\n" "$ART/${WALLPAPER_LIGHT:-$WALLPAPER}" "$ART/$WALLPAPER"; fi
  if [ -n "$LOCKSCREEN" ]; then test -f "art/$LOCKSCREEN"
    printf "\n[org/gnome/desktop/screensaver]\npicture-uri='file://%s'\npicture-options='zoom'\n" "$ART/$LOCKSCREEN"; fi
} > "$T/20-look"
if [ "${1:-}" = --preview ]; then cp "$T"/* "$2"/; echo "PREVIEW in $2"; exit 0; fi

sudo install -d "$B" "$ART"
for f in art/*; do [ -f "$f" ] && sudo install -m 644 "$f" "$ART/"; done
for v in 3 4; do for h in "$HOME/.config" "$G"; do
  f="$h/gtk-$v.0/gtk.css"; n=$(echo "$f" | tr / _)
  if sudo test -e "$f" && ! sudo grep -q 'generated from theme.conf' "$f" && ! sudo test -e "$B/$n"; then sudo cp -p "$f" "$B/$n"; fi
  o=$(sudo stat -c %u:%g "$h"); sudo install -d -o "${o%:*}" -g "${o#*:}" "$h/gtk-$v.0"
  sudo install -m 644 -o "${o%:*}" -g "${o#*:}" "$T/gtk$v.css" "$f"
done; done
if [ -n "${ICONS:-}" ]; then
  I=/usr/local/share/icons/$ICONS; sudo install -d "$I/scalable/apps"
  sudo install -m 644 art/icons/*.svg "$I/scalable/apps/"
  sudo install -d "$I/scalable/places"; python3 warm-folders.py "$ACCENT" /usr/share/icons/Adwaita/scalable/places "$T/places"
  sudo install -m 644 "$T"/places/*.svg "$I/scalable/places/"
  printf '[Icon Theme]\nName=%s\nInherits=Adwaita,hicolor\nDirectories=scalable/apps,scalable/places\n\n[scalable/places]\nSize=128\nMinSize=16\nMaxSize=512\nType=Scalable\nContext=Places\n\n[scalable/apps]\nSize=64\nMinSize=16\nMaxSize=512\nType=Scalable\nContext=Applications\n' "$ICONS" | sudo tee "$I/index.theme" >/dev/null
fi
sudo install -m 644 "$T/20-look" /etc/dconf/db/local.d/20-look
sudo dconf update
if [ -n "$LOGO" ]; then
  sudo install -Dm 644 "art/$LOGO" "/usr/share/icons/hicolor/512x512/apps/surface-look-logo.png"
  sudo gtk-update-icon-cache -q /usr/share/icons/hicolor || true
  grep -q '^LOGO=' /etc/os-release || echo LOGO=surface-look-logo | sudo tee -a /etc/os-release >/dev/null
fi
echo APPLIED
