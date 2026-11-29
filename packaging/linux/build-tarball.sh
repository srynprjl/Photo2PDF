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

tar -C "$work" -czf "$dist/photo2pdf-${version}-linux-x86_64.tar.gz" \
  "photo2pdf-$version"

echo "$dist/photo2pdf-${version}-linux-x86_64.tar.gz"
