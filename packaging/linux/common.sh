# Shared staging for the Linux packages, sourced by the build-*.sh scripts.
#
# Every format installs the same tree, because the Flutter bundle only works
# when binary, lib/ and data/ stay together next to each other:
#
#   /opt/photo2pdf/                 the bundle (photo2pdf, lib/, data/)
#   /usr/bin/photo2pdf              symlink into it
#   /usr/share/applications/com.sysnefo.photo2pdf.desktop
#   /usr/share/icons/hicolor/.../apps/com.sysnefo.photo2pdf.png
#
# The bundle is built by `flutter build linux --release`; point
# PHOTO2PDF_BUNDLE at a different bundle directory to package that one.

# BASH_SOURCE rather than $0: this file is sourced, so $0 is the caller's path
# and the root has to come from where this file actually lives.
project_root=$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd)
bundle_dir=${PHOTO2PDF_BUNDLE:-$project_root/build/linux/x64/release/bundle}
dist=$project_root/dist
desktop_id=com.sysnefo.photo2pdf

version=$(sed -n 's/^version: *\([0-9][0-9.]*\).*/\1/p' "$project_root/pubspec.yaml" | head -1)
build_number=$(sed -n 's/^version: *[0-9][0-9.]*+\([0-9][0-9]*\).*/\1/p' "$project_root/pubspec.yaml" | head -1)
build_number=${build_number:-1}

if [ -z "$version" ]; then
  echo "Could not read the version from pubspec.yaml." >&2
  exit 1
fi

require_bundle() {
  if [ ! -x "$bundle_dir/photo2pdf" ]; then
    echo "No Linux release bundle at $bundle_dir" >&2
    echo "Build it first: flutter build linux --release" >&2
    exit 1
  fi
}

# stage_app_tree <root-dir>
stage_app_tree() {
  root=$1
  install -d "$root/opt/photo2pdf" "$root/usr/bin" \
    "$root/usr/share/applications" "$root/usr/share/icons"
  install -m755 "$bundle_dir/photo2pdf" "$root/opt/photo2pdf/photo2pdf"
  cp -a "$bundle_dir/lib" "$root/opt/photo2pdf/lib"
  cp -a "$bundle_dir/data" "$root/opt/photo2pdf/data"
  ln -sf /opt/photo2pdf/photo2pdf "$root/usr/bin/photo2pdf"
  install -m644 "$project_root/linux/packaging/$desktop_id.desktop" \
    "$root/usr/share/applications/$desktop_id.desktop"
  cp -a "$project_root/linux/packaging/icons/hicolor" "$root/usr/share/icons/"
  # The rpm and Arch packages declare GPL-3.0-or-later, so each ships the text
  # in the shared licences directory; the deb moves it to its doc directory.
  if [ -f "$project_root/LICENSE" ]; then
    install -Dm644 "$project_root/LICENSE" \
      "$root/usr/share/licenses/photo2pdf/LICENSE"
  fi
  # The bundle's own entry says `photo2pdf`, which only resolves for a bundle
  # run from its directory; an installed copy is launched from /opt.
  sed -i \
    -e "s|^Exec=.*|Exec=/opt/photo2pdf/photo2pdf %U|" \
    -e "s|^TryExec=.*|TryExec=/opt/photo2pdf/photo2pdf|" \
    "$root/usr/share/applications/$desktop_id.desktop"
}
