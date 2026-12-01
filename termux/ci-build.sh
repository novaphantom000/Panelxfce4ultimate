#!/data/data/com.termux/files/usr/bin/bash
# Runs INSIDE the termux/termux-docker:aarch64 container (see .github/workflows/termux.yml).
#   /src = read-only checkout, /out = writable output dir
set -euo pipefail
export DEBIAN_FRONTEND=noninteractive

pkg update -y
pkg install -y x11-repo
pkg update -y   # refresh the index so x11-repo packages (gtk3, xfce4-panel, ...) are visible
# Termux has no "meson" package: it comes from pip. clang/ninja/pkg-config are normal packages.
pkg install -y clang ninja pkg-config dpkg binutils python python-pip \
  gtk3 xfce4-panel libxfce4ui libxfce4util xfconf libwnck \
  libx11 libxtst libdbusmenu libdbusmenu-gtk3
pip install meson || pip install --break-system-packages meson
meson --version

cp -r /src "$HOME/src"
cd "$HOME/src"
VER=$(sed -n "s/^ *version: *'\([^']*\)'.*/\1/p" meson.build | head -n1)

meson setup build --prefix="$PREFIX" --buildtype=release -Dstrip=true -Dwerror=false
ninja -C build

STAGE="$HOME/stage"
DESTDIR="$STAGE" meson install -C build --no-rebuild

# Termux .debs keep files under data/data/com.termux/files/usr/...; DESTDIR gives exactly that.
mkdir -p "$STAGE/DEBIAN"
cat > "$STAGE/DEBIAN/control" <<CTL
Package: xfce4-ultimate-shell
Version: ${VER}
Architecture: aarch64
Maintainer: novaphantom000
Depends: gtk3, xfce4-panel, libxfce4ui, libxfce4util, xfconf, libwnck, libx11, libxtst, libdbusmenu, libdbusmenu-gtk3
Recommends: vala-panel-appmenu, pavucontrol
Homepage: https://github.com/novaphantom000/Panelxfce4ultimate
Description: macOS/Windows/GNOME-style desktop shell plugin for the XFCE panel (Termux build)
CTL
OUT="xfce4-ultimate-shell_${VER}_aarch64.deb"
dpkg-deb --build --root-owner-group "$STAGE" "$HOME/$OUT"

# --- smoke test: it is aarch64, it installs, the files are where the panel looks ---
SO="$STAGE$PREFIX/lib/xfce4/panel/plugins/libultimateshell.so"
test -f "$SO"
readelf -h "$SO" | grep -E 'Machine:.*AArch64'
test -f "$STAGE$PREFIX/share/xfce4/panel/plugins/ultimateshell.desktop"
dpkg -i "$HOME/$OUT"
test -f "$PREFIX/lib/xfce4/panel/plugins/libultimateshell.so"
ls "$PREFIX"/lib/gtk-3.0/modules/ 2>/dev/null | grep ultimate-accels || echo "note: accels module not in gtk-3.0/modules"

cp "$HOME/$OUT" /out/
echo "Built $OUT"
