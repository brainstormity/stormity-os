#!/bin/sh
# Startup screen. Run on the Surface in this folder:  sh set-splash.sh   (undo:  sh set-splash.sh --undo)
# If it ever causes trouble: boot menu (Esc) > Advanced options > a "recovery mode" entry starts without it.
set -eu
cd "$(dirname "$0")"; export PATH=$PATH:/usr/sbin:/sbin LC_ALL=C DEBIAN_FRONTEND=noninteractive
P=/usr/share/plymouth/themes/surface-look; K=$(ls /boot/vmlinuz-* | sort -V | tail -1 | sed 's,.*/vmlinuz-,,')
if [ "${1:-}" = --undo ]; then
  sudo rm -f /etc/default/grub.d/splash.cfg; sudo update-grub
  sudo apt-get purge -y plymouth; sudo rm -rf "$P"; sudo update-initramfs -u -k "$K"; echo UNDONE; exit 0
fi
sudo apt-get install -y --no-install-recommends plymouth
sudo install -d "$P" /var/backups/surface-look
[ -e "/var/backups/surface-look/initrd.img-$K" ] || sudo cp -p "/boot/initrd.img-$K" /var/backups/surface-look/
sudo install -m 644 art/splash.png art/splash-pen.png "$P/"
printf '[Plymouth Theme]\nName=Surface look\nDescription=Startup screen\nModuleName=script\n\n[script]\nImageDir=%s\nScriptFile=%s/surface-look.script\n' "$P" "$P" | sudo tee "$P/surface-look.plymouth" >/dev/null
sudo tee "$P/surface-look.script" >/dev/null <<'C'
Window.SetBackgroundTopColor(0.110, 0.078, 0.059);
Window.SetBackgroundBottomColor(0.110, 0.078, 0.059);
W = Window.GetWidth(); H = Window.GetHeight();
pic = Image("splash.png");
k = Math.Max(W / pic.GetWidth(), H / pic.GetHeight());
x = Window.GetX() + (W - pic.GetWidth() * k) / 2;
y = Window.GetY() + (H - pic.GetHeight() * k) / 2;
s = Sprite(pic.Scale(pic.GetWidth() * k, pic.GetHeight() * k));
s.SetPosition(x, y, 1);
pen = Image("splash-pen.png");
p = Sprite(pen.Scale(pen.GetWidth() * k, pen.GetHeight() * k));
p.SetPosition(x + PENX * k, y + PENY * k, 2);
t = 0;
fun refresh() {            # only the blue strokes pulse gently
  t++;
  p.SetOpacity(0.65 - 0.35 * Math.Cos(t / 12));
}
Plymouth.SetRefreshFunction(refresh);
C
read PX PY < art/splash-pen.pos; sudo sed -i "s/PENX/$PX/; s/PENY/$PY/" "$P/surface-look.script"
sudo plymouth-set-default-theme surface-look
echo 'GRUB_CMDLINE_LINUX_DEFAULT="quiet splash loglevel=3 vt.global_cursor_default=0"' | sudo tee /etc/default/grub.d/splash.cfg >/dev/null
sudo update-initramfs -u -k "$K"
sudo update-grub
echo SPLASH-DONE
