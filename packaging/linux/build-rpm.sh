#!/bin/bash
# Builds dist/photo2pdf-<version>-<release>.x86_64.rpm from the Linux release
# bundle. Needs rpmbuild (`pacman -S rpm-tools` / `dnf install rpm-build`).
set -eu
. "$(dirname -- "$0")/common.sh"
require_bundle

if ! command -v rpmbuild >/dev/null 2>&1; then
  echo "rpmbuild is not installed; install it and run this again." >&2
  exit 1
fi

work=$project_root/build/packages/rpm
rm -rf "$work"
mkdir -p "$work/root" "$work/rpmbuild" "$dist"
stage_app_tree "$work/root"

rpmbuild -bb \
  --define "_topdir $work/rpmbuild" \
  --define "_sourcedir $work" \
  --define "_appversion $version" \
  --define "_apprelease $build_number" \
  --define "_rpmdir $work/rpmbuild/RPMS" \
  "$project_root/packaging/linux/photo2pdf.spec"

cp "$work"/rpmbuild/RPMS/x86_64/*.rpm "$dist/"
echo "$dist/$(basename "$(ls "$work"/rpmbuild/RPMS/x86_64/*.rpm | head -1)")"
