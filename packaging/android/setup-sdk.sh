#!/bin/bash
# Puts an Android SDK that this app can build with into a folder of your choice,
# and accepts the licences, so no `flutter config --android-sdk` is needed.
#
# The pieces come from the Flutter in your PATH: its compileSdkVersion and
# ndkVersion are what the Gradle files ask for, so the two cannot drift apart.
#
# Usage: ./packaging/android/setup-sdk.sh [folder]
#   ./packaging/android/setup-sdk.sh                     # .toolchain/android-sdk
#   ./packaging/android/setup-sdk.sh /opt/android-sdk    # an SDK you already own
#
# Later builds then run without any setup:
#   ./packaging/android/build-apk.sh --release
set -eu

project_root=$(cd "$(dirname -- "$0")/../.." && pwd)
# Absolute, because the path goes into android/local.properties, and Gradle is
# started from the android folder.
mkdir -p "${1:-$project_root/.toolchain/android-sdk}"
sdk=$(cd "${1:-$project_root/.toolchain/android-sdk}" && pwd)

for tool in curl unzip java; do
  if ! command -v "$tool" >/dev/null; then
    echo "$tool is needed but not installed." >&2
    exit 1
  fi
done

flutter_bin=$(command -v flutter) || {
  echo "flutter is not on PATH." >&2
  exit 1
}
flutter_root=$(cd "$(dirname -- "$(readlink -f "$flutter_bin")")/.." && pwd)
extension=$flutter_root/packages/flutter_tools/gradle/src/main/kotlin/FlutterExtension.kt

# The versions this Flutter release builds with, with fallbacks for a layout
# change in the Flutter SDK.
compile_sdk=$(sed -n 's/.*val compileSdkVersion: Int = \([0-9][0-9]*\).*/\1/p' "$extension" | head -1)
ndk=$(sed -n 's/.*val ndkVersion: String = "\(.*\)".*/\1/p' "$extension" | head -1)
compile_sdk=${compile_sdk:-36}
ndk=${ndk:-28.2.13676358}
build_tools="$compile_sdk.0.0"

sdkmanager=$sdk/cmdline-tools/latest/bin/sdkmanager
if [ ! -x "$sdkmanager" ]; then
  echo "Downloading the Android command line tools into $sdk"
  temp=$(mktemp -d)
  trap 'rm -rf "$temp"' EXIT
  url=https://dl.google.com/android/repository/commandlinetools-linux-11076708_latest.zip
  curl -fL --retry 2 -o "$temp/tools.zip" "$url"
  unzip -q "$temp/tools.zip" -d "$temp"
  mkdir -p "$sdk/cmdline-tools"
  rm -rf "$sdk/cmdline-tools/latest"
  mv "$temp/cmdline-tools" "$sdk/cmdline-tools/latest"
fi

echo "Accepting the SDK licences"
yes | "$sdkmanager" --sdk_root="$sdk" --licenses >/dev/null 2>&1 || true

echo "Installing platform $compile_sdk, build-tools $build_tools and NDK $ndk"
"$sdkmanager" --sdk_root="$sdk" --install \
  "platform-tools" \
  "platforms;android-$compile_sdk" \
  "build-tools;$build_tools" \
  "ndk;$ndk"

# The build script tests for exactly these, so they are tested here too.
missing=
for path in "platforms/android-$compile_sdk" "build-tools/$build_tools" "ndk/$ndk" \
  "licenses/android-sdk-license"; do
  [ -e "$sdk/$path" ] || missing="$missing $path"
done
if [ -n "$missing" ]; then
  echo "The SDK is still incomplete, missing:$missing" >&2
  exit 1
fi

# A build reads this first, so the path is recorded even if the folder is not
# picked up from the environment later.
printf 'sdk.dir=%s\n' "$sdk" >"$project_root/android/local.properties"

echo
echo "Ready: $sdk"
echo "Build with: ./packaging/android/build-apk.sh --release"
