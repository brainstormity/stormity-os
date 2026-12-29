# Third-party parts

Nothing from another project is copied into this repository as a file. The scripts install or use these:

| Part | How it is used | Licence |
| --- | --- | --- |
| Debian 13 and its packages (Phosh, phrog, greetd, Firefox ESR, GNOME apps, Plymouth, tcc and others) | installed from Debian by the scripts | each package's own, see `/usr/share/doc/<package>/copyright` |
| phosh-osk-stub, the on-screen keyboard | installed from Debian and not modified. The layout files here use its format and replace its layouts at run time; its stylesheet is read on the tablet during installation | see its package |
| Adwaita folder icons | recoloured on the tablet during installation, not included here | see `adwaita-icon-theme` |
| Montserrat | interface font from Debian's `fonts-montserrat`. The lettering in the logo and startup screen was drawn with Montserrat Black; no font file is included | SIL Open Font License 1.1 |
| Pillow | only needed to draw the artwork again | see Pillow |

The wallpapers, logo, startup screen and app icons are drawn by `look/make-art.py`.

Debian is a registered trademark of Software in the Public Interest, Inc. Surface is a trademark of Microsoft.
This project is not affiliated with or endorsed by either.
