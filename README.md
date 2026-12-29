# Stormity OS

A light, touch-first tablet system for the Surface Pro 3. It is a set of scripts that turn a minimal Debian 13 install
into a tablet with a touch login screen, an on-screen keyboard and a small set of apps: Firefox, Files, Terminal and Settings.
All software comes from Debian.

## Use at your own risk

Stormity OS is an experimental build, made for fun and for trying things out. It comes with no warranty or guarantee of any kind.
It may not be secure, it may break, and installing it can erase data. Don't rely on it for important or sensitive work, and back
up your files first.

## Hardware

Built for one Surface Pro 3 (Intel i5, 4 GB memory, 2160x1440 screen). Other models are untested.

## Install

Back up the tablet first: installing Debian erases the drive you choose.

1. Install Debian 13 without a desktop, with a user that has sudo.
2. Copy this folder to the tablet and open a terminal in it.
3. Run `sh setup.sh`. It installs the packages and writes the settings. It is safe to run again.
4. If Wi-Fi was set up by the Debian installer, move it to NetworkManager so that it shows up in Settings. This can cut the
   connection, so arm the undo first. It puts the old setup back after 4 minutes unless you stop it:

   ```sh
   sudo cp -an /etc/network/interfaces /root/interfaces.orig
   sudo install -m 700 wifi-rollback.sh /usr/local/sbin/wifi-rollback
   sudo install -m 700 wifi-migrate.py /usr/local/sbin/wifi-migrate
   sudo systemd-run --unit=wifi-rollback --on-active=4min /usr/local/sbin/wifi-rollback
   sudo systemd-run --unit=wifi-migrate --on-active=2s /usr/local/sbin/wifi-migrate
   ```

   When Wi-Fi works again (the address may have changed), keep it: `sudo systemctl stop wifi-rollback.timer`.
   The password is read on the tablet and stays there. `/root/interfaces.orig` contains it too, so delete that file
   once you no longer need the undo.
5. Run these in this order, then restart:

   | Script | What it does |
   | --- | --- |
   | `sh look/set-name.sh` | shows the system under the name in `look/name.conf` |
   | `sh look/apply-theme.sh` | colours, font, wallpaper and icons from `look/theme.conf` |
   | `sh look/set-splash.sh` | startup screen |
   | `sh look/set-logo.sh` | logo in Settings > About |
   | `sh look/simple-apps.sh` | plain app names, technical launchers hidden |
   | `sh look/set-keyboard.sh` | the keyboard, normal or split for thumbs |
   | `sh keyboard-close/install.sh` | a tap on an empty area closes the keyboard; also runs the key that switches layouts |
   | `sh lean.sh` | turns off background helpers this tablet does not need |
   | `sh pin/install.sh` | optional: a PIN for the login and lock screens |
   | `sh power-off/install.sh` | optional: Power Off also works on the lock and login screens |

The scripts use `sudo` and ask for your password. They never turn that off.

## What it changes

- Installs packages, starts the login screen at boot and hides the boot menu. Press Esc in the first 2 seconds to open it.
- Writes system settings under `/etc` (dconf, Firefox policies, GRUB, greetd) and its own files under `/usr/local`.
- Keeps `ID=debian`, so Debian updates keep working.
- **Keyboard:** a small root service reads the touch screen and reports only that a tap happened, never where.
  The packaged keyboard is not modified.
- **PIN:** nobody has a PIN until they set one with the Login PIN app. Only a salted hash is stored, readable by root.
  After 5 wrong PINs it is off until the password is used. It does not work for SSH, sudo, su or the text console.
- **Power Off:** anyone holding the tablet can switch it off without logging in; it still asks for confirmation.
  A check at the next restart removes the add-on if no login screen comes up.

## Undo

Every script in the table in step 5 takes `--undo`, for example `sh look/apply-theme.sh --undo`. Undo them in reverse order.
`setup.sh` has no undo. To go back completely, reinstall Debian.

## Known gaps

- There is no ready-made image: you install Debian yourself first.
- The screen size and scale are fixed for the Surface Pro 3.
- The keyboard has a US English layout only, with accents on a long press.
- The Wi-Fi step only handles a WPA password network set up by the Debian installer. It finds the network interface by
  itself; that part has not been tried on a tablet since it was added.
- The keyboard and Power Off add-ons rely on how the current Debian 13 packages work inside, so a large update may break them.
- The backup made by `set-splash.sh` is of the startup files only. Keep a USB stick with Debian for rescue.

## Changing the look

Edit `look/theme.conf` and run `look/apply-theme.sh` again. To draw the pictures again on any computer with Pillow:

```sh
python3 look/make-art.py look/art /path/to/Montserrat-Black.otf
python3 look/make-keyboard.py look/keyboard
```

`test-touch.py` (simulated taps, needs `python3-libevdev`) and `test-screenshot.sh` are for testing over SSH. Run them with sudo on the tablet.

See [THIRD-PARTY.md](THIRD-PARTY.md) for third-party parts.
