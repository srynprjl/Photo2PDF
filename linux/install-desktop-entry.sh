#!/bin/sh
# Registers Photo2PDF with the desktop, so the task bar, the dock and the app
# grid can draw its icon.
#
# A Wayland window carries no icon of its own: GTK's window icons only reach
# X11. Instead the shell looks the window's app id up as <app id>.desktop. Our
# app id is com.sysnefo.photo2pdf (APPLICATION_ID in linux/CMakeLists.txt, put
# into g_set_prgname() in my_application.cc), so this installs
# com.sysnefo.photo2pdf.desktop and the icons its Icon= key names. Neither
# belongs in the build bundle: the shell only searches the XDG data dirs.
#
# Usage: ./install-desktop-entry.sh [path to the photo2pdf binary]
set -eu

here=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)

if [ -n "${1:-}" ]; then
  binary=$1
else
  binary=
  for candidate in \
    "$here/../build/linux/x64/release/bundle/photo2pdf" \
    "$here/../build/linux/x64/debug/bundle/photo2pdf"
  do
    if [ -x "$candidate" ]; then
      binary=$candidate
      break
    fi
  done
  binary=${binary:-$here/../build/linux/x64/release/bundle/photo2pdf}
fi

if [ ! -x "$binary" ]; then
  echo "No runnable photo2pdf at $binary." >&2
  echo "Build it first, or pass the path: $0 <bundle>/photo2pdf" >&2
  exit 1
fi

binary=$(CDPATH= cd -- "$(dirname -- "$binary")" && pwd)/$(basename -- "$binary")

data=${XDG_DATA_HOME:-$HOME/.local/share}
applications=$data/applications
icons=$data/icons

mkdir -p "$applications" "$icons"

sed -e "s|^Exec=.*|Exec=$binary %U|" \
    -e "s|^TryExec=.*|TryExec=$binary|" \
    "$here/packaging/com.sysnefo.photo2pdf.desktop" \
    > "$applications/com.sysnefo.photo2pdf.desktop"

cp -R "$here/packaging/icons/hicolor/." "$icons/hicolor/"

if command -v gtk-update-icon-cache >/dev/null 2>&1; then
  gtk-update-icon-cache -qtf "$icons/hicolor" 2>/dev/null || true
fi
if command -v update-desktop-database >/dev/null 2>&1; then
  update-desktop-database -q "$applications" 2>/dev/null || true
fi

echo "Installed $applications/com.sysnefo.photo2pdf.desktop"
echo "Installed the icons under $icons/hicolor"
echo "Launched as $binary"
