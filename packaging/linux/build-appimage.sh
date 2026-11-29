#!/bin/bash
# Builds dist/Photo2PDF-<version>-x86_64.AppImage from the Linux release bundle.
#
# Needs appimagetool on PATH (or APPIMAGETOOL=/path/to/appimagetool). Without
# FUSE, run it with APPIMAGE_EXTRACT_AND_RUN=1.
set -eu
. "$(dirname -- "$0")/common.sh"
require_bundle

tool=${APPIMAGETOOL:-appimagetool}
if ! command -v "$tool" >/dev/null 2>&1 && [ ! -x "$tool" ]; then
  echo "appimagetool not found. Download it from" >&2
  echo "  https://github.com/AppImage/appimagetool/releases (continuous, x86_64)" >&2
  echo "and pass APPIMAGETOOL=/path/to/appimagetool to this script." >&2
  exit 1
fi

work=$project_root/build/packages/appimage
appdir=$work/AppDir
rm -rf "$work"
mkdir -p "$appdir/usr" "$dist"

# The whole bundle under usr/, so the binary still finds its data/ and lib/.
cp -a "$bundle_dir/." "$appdir/usr/"
if [ -f "$project_root/LICENSE" ]; then
  cp "$project_root/LICENSE" "$appdir/usr/LICENSE"
fi

cat > "$appdir/AppRun" <<'EOF'
#!/bin/sh
HERE=$(dirname "$(readlink -f "$0")")
export LD_LIBRARY_PATH="$HERE/usr/lib${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
exec "$HERE/usr/photo2pdf" "$@"
EOF
chmod 755 "$appdir/AppRun"

cp "$project_root/linux/packaging/$desktop_id.desktop" \
  "$appdir/$desktop_id.desktop"
cp "$project_root/linux/packaging/icons/hicolor/512x512/apps/$desktop_id.png" \
  "$appdir/$desktop_id.png"

# appimagetool insists on a version string and an architecture.
export ARCH=x86_64
export VERSION=$version
"$tool" --no-appstream "$appdir" "$dist/Photo2PDF-${version}-x86_64.AppImage"

echo "$dist/Photo2PDF-${version}-x86_64.AppImage"
