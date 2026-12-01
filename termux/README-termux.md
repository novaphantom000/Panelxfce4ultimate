# Termux (aarch64) notes

Tested target: Termux + `x11-repo` + termux-x11, XFCE 4.20 (Termux ships xfce4-panel 4.20.x).

    pkg install git && git clone <your fork> && cd xfce4-ultimate-shell
    sh termux/build-termux.sh

Dependencies all exist in the Termux repos: `libdbusmenu-gtk3` (sub-package of
`libdbusmenu`), `libwnck`, `libxfce4ui`, `xfconf`, `xfce4-panel`, `libxtst`, and
`vala-panel-appmenu` (provides `appmenu-gtk-module` for the global menu).

What was changed for Termux (all harmless on desktop Linux):
- install prefix and `sh` path are baked in at build time (`ULTIMATE_PREFIX`, `ULTIMATE_SH`)
  instead of hard-coded `/usr` and `/bin/sh`
- app-menu cache goes to `$TMPDIR` instead of `/tmp`
- theme/icon/pixmap/libexo lookups also search `$PREFIX`

Known limits on Android: no polkit/`pkexec` (the "Run as administrator" items will not work),
no systemd (power/session items), `/proc` and `/sys` are restricted so battery, backlight,
Wi-Fi and "About this computer" info may be empty. Wayland is not supported (X11 only).
