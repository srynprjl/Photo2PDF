#!/bin/bash
# One version, three places: the tag, pubspec.yaml, and packaging/arch/PKGBUILD.
#
# The Arch recipe looks for a tarball named after its pkgver, so drift is not
# cosmetic: the arch job fails looking for a source that was never built, and
# the release ends up with assets whose names disagree with the tag.
#
# Usage: ./packaging/check-version.sh [tag]     (omit the tag outside releases)
set -eu
. "$(dirname -- "$0")/linux/common.sh"

tag=${1:-}
pkgbuild_file=$project_root/packaging/arch/PKGBUILD
pkgbuild_version=$(sed -n 's/^pkgver=\(.*\)$/\1/p' "$pkgbuild_file")
status=0

if [ -z "$pkgbuild_version" ]; then
  echo "Could not read pkgver from $pkgbuild_file." >&2
  status=1
elif [ "$pkgbuild_version" != "$version" ]; then
  echo "packaging/arch/PKGBUILD has pkgver='$pkgbuild_version' but pubspec.yaml says '$version'." >&2
  status=1
fi

if [ -n "$tag" ]; then
  case $tag in
    v*) tag_version=${tag#v} ;;
    *) tag_version=$tag ;;
  esac
  if [ "$tag_version" != "$version" ]; then
    echo "tag '$tag' does not match version '$version' in pubspec.yaml." >&2
    status=1
  fi
fi

if [ "$status" -eq 0 ]; then
  echo "version $version agrees with pubspec.yaml and packaging/arch/PKGBUILD${tag:+, and with tag $tag}"
fi
exit "$status"
