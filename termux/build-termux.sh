#!/data/data/com.termux/files/usr/bin/sh
# Build & install Ultimate Shell for XFCE on Termux (aarch64) with termux-x11.
#   sh termux/build-termux.sh
set -e

[ -n "$PREFIX" ] || { echo "Run this inside Termux."; exit 1; }

pkg update -y
pkg install -y x11-repo
pkg update -y   # refresh the index so x11-repo packages become visible
# Everything below is in the official Termux repos (x11-repo) except meson, which comes from pip.
# Termux packages ship their headers, so there are no separate -dev packages.
pkg install -y clang ninja pkg-config git python python-pip \
  gtk3 xfce4-panel libxfce4ui libxfce4util xfconf libwnck \
  libx11 libxtst libdbusmenu libdbusmenu-gtk3
pip install meson || pip install --break-system-packages meson
# Optional: global menu for GTK apps (macOS layout), mixer
pkg install -y vala-panel-appmenu pavucontrol 2>/dev/null || true

SRC=$(cd "$(dirname "$0")/.." && pwd)
BUILD="$HOME/build-ultimate-shell"
rm -rf "$BUILD"
meson setup "$BUILD" "$SRC" --prefix="$PREFIX" --buildtype=release -Dwerror=false
ninja -C "$BUILD"
ninja -C "$BUILD" install

echo
echo "Installed. Restart the panel inside your termux-x11 session:  xfce4-panel -r"
echo "Then: right-click panel > Panel > Add New Items... > Ultimate Shell"
