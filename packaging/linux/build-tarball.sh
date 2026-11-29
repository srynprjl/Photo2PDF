#!/bin/bash
# Builds dist/photo2pdf-<version>-linux-x86_64.tar.gz: the plain bundle, for
# distributions that have no package of their own. Unpack and run ./photo2pdf.
set -eu
. "$(dirname -- "$0")/common.sh"
require_bundle

work=$project_root/build/packages/tar
rm -rf "$work"
mkdir -p "$work/photo2pdf-$version" "$dist"
cp -a "$bundle_dir/." "$work/photo2pdf-$version/"
# The tarball is the whole distribution for the systems without a package
# format, so the licence text travels with it (and the Arch recipe reads it
# from here).
if [ -f "$project_root/LICENSE" ]; then
  cp "$project_root/LICENSE" "$work/photo2pdf-$version/LICENSE"
fi

tar -C "$work" -czf "$dist/photo2pdf-${version}-linux-x86_64.tar.gz" \
  "photo2pdf-$version"

echo "$dist/photo2pdf-${version}-linux-x86_64.tar.gz"
