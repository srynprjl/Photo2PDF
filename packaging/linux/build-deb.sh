#!/bin/bash
# Builds dist/photo2pdf_<version>_amd64.deb from the Linux release bundle.
#
# The package is assembled by hand and packed with `ar`, so this works on any
# distribution: no dpkg-deb, debhelper or debian/rules needed.
set -eu
. "$(dirname -- "$0")/common.sh"
require_bundle

work=$project_root/build/packages/deb
root=$work/root
rm -rf "$work"
mkdir -p "$root/DEBIAN" "$dist"
stage_app_tree "$root"

installed_size=$(du -sk "$root" | cut -f1)

cat > "$root/DEBIAN/control" <<EOF
Package: photo2pdf
Version: ${version}-${build_number}
Architecture: amd64
Maintainer: Shreyan Parajuli <account@sysnefo.com>
Installed-Size: ${installed_size}
Depends: libgtk-3-0, libglib2.0-0, libstdc++6, zlib1g
Section: graphics
Priority: optional
Homepage: https://github.com/srynprjl/Photo2PDF
Description: Turn photos into one PDF, and a PDF back into photos
 Photo2PDF is an offline photo-to-PDF converter. Pick photos, reorder them,
 choose the page size, orientation, fit and compression, and save the PDF;
 it also converts a PDF back into one JPEG per page.
EOF

(cd "$root" && find opt usr -type f -exec md5sum {} + > DEBIAN/md5sums)

(cd "$root" && tar --exclude=./DEBIAN -cJf "$work/data.tar.xz" .)
(cd "$root/DEBIAN" && tar -cJf "$work/control.tar.xz" .)
printf '2.0\n' > "$work/debian-binary"

(cd "$work" && ar rcs "$dist/photo2pdf_${version}_amd64.deb" \
  debian-binary control.tar.xz data.tar.xz)

echo "$dist/photo2pdf_${version}_amd64.deb"
