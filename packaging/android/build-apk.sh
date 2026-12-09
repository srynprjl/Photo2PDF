#!/bin/bash
# Builds the Android APK with the SDK this checkout can actually use.
#
# `flutter build apk` takes the SDK from `flutter config --android-sdk`, then
# ANDROID_HOME, then ANDROID_SDK_ROOT. On a machine with a half-installed SDK in
# one of those places the build stops on a licence traceback. This script looks
# for a complete SDK (platform, licences, NDK) in the usual places, sets
# ANDROID_HOME for this run only, and hands everything else to flutter.
#
# Usage: ./packaging/android/build-apk.sh [flutter build apk arguments]
#   ./packaging/android/build-apk.sh --release --dart-define=FDROID=true
set -eu

project_root=$(cd "$(dirname -- "$0")/../.." && pwd)

# A folder can exist and still be useless, so each one is tested, not just found.
sdk_is_ready() {
  local dir=$1
  [ -n "$dir" ] && [ -d "$dir" ] || return 1
  compgen -G "$dir/platforms/android-*" >/dev/null || return 1
  [ -f "$dir/licenses/android-sdk-license" ] || return 1
  compgen -G "$dir/ndk/*" >/dev/null || return 1
  compgen -G "$dir/build-tools/*" >/dev/null || return 1
}

chosen=
for candidate in \
  "$project_root/.toolchain/android-sdk" \
  "${ANDROID_HOME:-}" \
  "${ANDROID_SDK_ROOT:-}" \
  "$HOME/Android/Sdk" \
  "/opt/android-sdk"; do
  if sdk_is_ready "$candidate"; then
    chosen=$candidate
    break
  fi
done

if [ -z "$chosen" ]; then
  echo "No complete Android SDK found." >&2
  echo "Looked in: .toolchain/android-sdk, ANDROID_HOME, ANDROID_SDK_ROOT, ~/Android/Sdk, /opt/android-sdk." >&2
  echo "Install one with: ./packaging/android/setup-sdk.sh .toolchain/android-sdk" >&2
  exit 1
fi

echo "Using Android SDK: $chosen"
export ANDROID_HOME=$chosen
export ANDROID_SDK_ROOT=$chosen
exec flutter build apk "$@"
