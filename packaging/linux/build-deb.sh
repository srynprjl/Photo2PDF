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

# Debian policy puts the licence in /usr/share/doc/<package>/copyright, not in
# the shared licences directory the rpm and Arch packages use, so the file is
# moved there and a machine-readable copyright is written beside it.
if [ -f "$root/usr/share/licenses/photo2pdf/LICENSE" ]; then
  install -d "$root/usr/share/doc/photo2pdf"
  mv "$root/usr/share/licenses/photo2pdf/LICENSE" \
    "$root/usr/share/doc/photo2pdf/LICENSE"
  rm -rf "$root/usr/share/licenses"
fi

cat > "$root/usr/share/doc/photo2pdf/copyright" <<'COPYRIGHT'
Format: https://www.debian.org/doc/packaging-manuals/copyright-format/1.0/
Upstream-Name: Photo2PDF
Source: https://github.com/srynprjl/Photo2PDF

Files: *
Copyright: 2026 Shreyan Parajuli <account@sysnefo.com>
License: GPL-3+
 This program is free software: you can redistribute it and/or modify it under
 the terms of the GNU General Public License as published by the Free Software
 Foundation, either version 3 of the License, or (at your option) any later
 version.
 .
 This program is distributed in the hope that it will be useful, but WITHOUT ANY
 WARRANTY; without even the implied warranty of MERCHANTABILITY or FITNESS FOR A
 PARTICULAR PURPOSE.  See the GNU General Public License for more details.
 .
 You should have received a copy of the GNU General Public License along with
 this program.  If not, see <https://www.gnu.org/licenses/>.
 .
 On Debian systems the complete text of the GNU General Public License version 3
 is in /usr/share/common-licenses/GPL-3; a copy also ships beside this file as
 /usr/share/doc/photo2pdf/LICENSE.
COPYRIGHT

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
