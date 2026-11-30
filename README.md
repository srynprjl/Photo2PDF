# Photo2PDF

Turn a pile of photos into one PDF — or a PDF back into photos. Runs on Android
and Linux, built with Flutter and Material 3, and does everything on the device:
nothing is uploaded anywhere.

<img src="docs/screenshots/photos-to-pdf.png" alt="Photos to PDF screen with a photo in the list and the output options open" width="300"> <img src="docs/screenshots/pdf-to-photos.png" alt="PDF to photos screen with a chosen PDF and the resolution picker" width="300">

## Two modes

**To PDF** — pick photos from the gallery, the file browser or the camera (or
drop them straight onto the desktop window), drag them into the order you want,
and get a single PDF.

On Linux and Windows the whole window becomes a drop target while a file is
held over it, and unsupported files are named back to you instead of silently
vanishing.

- Any format the system can decode: JPEG, PNG, WebP, BMP, HEIC, TIFF, GIF.
- **Camera** on a phone, one tap from the main screen (**Take a photo**, or the
  camera icon in the top bar), so a page can be shot without leaving the app. A
  preview with a shutter, each tap adds a shot, and they all arrive together on
  **Done**; back keeps what you shot. Nothing leaves the device.
- Page size **As-is**, **A4**, **A5** or **Letter**. **As-is** is the default: the page
  is the photo's own shape, edge to edge, with no margin and no cropping, and
  the photo is embedded as it was taken. Orientation **Auto**, **Vertical** or
  **Horizontal** applies to the fixed sizes.
- **Fit** or **Fill**: fit keeps the whole photo and leaves white bands where
  the shapes disagree; fill scales it up until it covers the page and crops the
  edges. Only the fixed page sizes have bands to remove.
- Margin slider from 0 to 30 mm, with the exact value in millimetres beside
  it, and a line under the choices where one has a consequence: **Fill** says
  it crops the edges so the photo covers the page, **As-is** says the margin
  and orientation are not used. The suggested file name and the folder
  it will be saved to sit above the buttons, so both are known before **Create
  PDF** is pressed.
- Compression: **Original** keeps a JPEG byte for byte and only rewrites other
  formats; **Balanced** (~2000 px, quality 80) and **Small** (~1200 px, quality
  70) are for sharing by mail. A 4032 × 3024 test photo went 1.26 MB → 0.50 MB →
  0.13 MB.
- Optional **password** (RC4 128-bit, the standard security handler), so the
  document asks for it in any reader: `qpdf --show-encryption` reports RC4
  128-bit on a PDF made here, and the wrong password is refused.
- EXIF orientation is applied, so phone photos are never sideways, and any
  photo can be turned a quarter turn from its row in the list (**Rotate**) when
  the camera got it wrong. The turn happens on the pixels in a background
  isolate, so the thumbnail, the page shape and the PDF all agree; drag the
  rows to reorder, tap ✕ to remove.
- The output name is suggested from the photos and the time, and is made unique
  (`scan (2).pdf`) rather than overwriting.
- The PDF is built on a background isolate, so the window keeps scrolling and
  the buttons keep responding on a big set. While it works the panel shows a
  bar and `Page 5 of 12`, then `Writing the file…` — not a frozen spinner.
- The selection is kept on disk after every add, remove and reorder, so it
  survives a restart, a rotation and Android killing the app for memory. On the
  next launch a **Continue where you left off?** card offers it back, with the
  count and size, or **Start fresh** to throw it away.

**To photos** — choose a PDF, pick which pages and a resolution, and each page
comes out as a JPEG.

- **Locked PDFs** — a password-protected document asks for the password
  (again, if it is wrong) and then converts like any other. The password is
  kept in memory for that document only.
- **Pages** — leave the field empty for the whole document, or type a range
  like `1-3`, `2,5` or `1-3,7`. The line under the field says how many pages
  that is (`Will save 2 of 4 pages.`) before you press anything, and page
  numbers the document does not have are refused.

- **150 / 200 / 300 DPI** (default 200). 200 DPI gives 2338 × 1653 for an A4
  landscape page; 300 DPI is print quality at roughly twice the size.
- Pages are rendered and encoded one at a time on a background isolate, and
  each page is written before the next one starts, so a long document never
  holds all its pixels in memory and never stops the screen repainting — the
  bar and `Page 2 of 4` keep moving instead of freezing.
- Saved beside your PDFs as `holiday-page-1.jpg`, `holiday-page-2.jpg`, …

## Where files go

| | Default | Options |
|---|---|---|
| Android | `Downloads/Photo2PDF` | any folder, or ask every time |
| Linux desktop | `~/Downloads/Photo2PDF`, falling back to `~/Documents/Photo2PDF` | any folder, or ask every time |

The current selection lives in the app's own support folder, not in your
gallery: it is cleared when the list is cleared, when you choose Start fresh,
and it never leaves the device.

Settings — save folder, gallery vs. file browser vs. camera for picking, page
size, orientation, fit/fill, margin, compression — are remembered between
launches.

**Update check** — on launch the app asks GitHub for the latest release and
shows one dismissible line when a newer one exists, with a button to its
release page. **Not now** keeps it quiet for that version. It is the only
network request the app makes (see [Privacy](#privacy)).

## Build and run

Requires Flutter 3.50 or newer. For Android you also need the Android SDK; for
the desktop build the usual Flutter Linux toolchain (clang, cmake, ninja, GTK 3).
The PDF engine ships its own binaries, so there is nothing extra to install.

```bash
flutter pub get
flutter run                     # on the connected device or desktop
flutter build apk --release --split-per-abi   # Android APKs, one per ABI
flutter build appbundle --release             # Android AAB, for Play
flutter build linux --release   # Linux bundle
```

Checks:

```bash
flutter analyze                 # no issues
flutter test                    # 87 tests
```

## Packaging and releases

The Linux packages are all cut from `flutter build linux --release`; Windows,
macOS and Android are built by Flutter itself. Every one of them is built by
CI on a `v*` tag and attached to the GitHub release.

| Build | Artifact | What it installs |
|---|---|---|
| `flutter build windows --release` | CI zips `build/windows/x64/runner/Release/` as `Photo2PDF-<version>-windows-x64.zip` | the `.exe` with its DLLs and `data/`; unpack and run |
| `flutter build macos --release` | CI zips `build/macos/Build/Products/Release/photo2pdf.app` as `Photo2PDF-<version>-macos.zip` | drag the `.app` into Applications |
| `flutter build apk --release --split-per-abi` | `build/app/outputs/flutter-apk/app-<abi>-release.apk`; CI ships `Photo2PDF-<version>-android-<abi>.apk` for `armeabi-v7a`, `arm64-v8a` and `x86_64` | sideload the one matching the device; each carries a single ABI's libraries instead of all three |
| `cd android && ./gradlew bundleRelease` | `build/app/outputs/bundle/release/app-release.aab`; CI ships `Photo2PDF-<version>-android.aab` | upload to Play, which splits it by ABI, density and language; signed with `android/key.properties` when that file exists. `flutter build appbundle` builds the same thing, but then fails its own check for the native symbol tables this build deliberately drops (see below), so Gradle runs the task directly |
| `packaging/linux/build-tarball.sh` | `dist/photo2pdf-<version>-linux-x86_64.tar.gz` | nothing: unpack anywhere and run `./photo2pdf` |
| `packaging/linux/build-deb.sh` | `dist/photo2pdf_<version>_amd64.deb` | `/opt/photo2pdf`, a `/usr/bin/photo2pdf` symlink, the desktop entry and the hicolor icons |
| `packaging/linux/build-rpm.sh` | `dist/photo2pdf-<version>-<release>.x86_64.rpm` | the same layout, through `rpmbuild` |
| `packaging/arch/PKGBUILD` | `photo2pdf-<version>-1-x86_64.pkg.tar.zst` | the same layout, through pacman |
| `packaging/linux/build-appimage.sh` | `dist/Photo2PDF-<version>-x86_64.AppImage` | one file; the bundle sits under `usr/` in it and `AppRun` starts it |

The deb, rpm, Arch package and AppImage share one layout (`packaging/linux/common.sh`):
the Flutter bundle in `/opt/photo2pdf` (binary, `lib/` and `data/` have to stay
together), `/usr/bin/photo2pdf` pointing at it, and
`com.sysnefo.photo2pdf.desktop` with its hicolor icons in `/usr/share` — that
entry's `Icon=` is what Wayland task bars draw, since a Wayland window has no
icon of its own.

`build-deb.sh` assembles the archive and packs it with `ar`, so it needs no
`dpkg-deb`. `build-appimage.sh` needs appimagetool
(`APPIMAGETOOL=/path/to/appimagetool ./packaging/linux/build-appimage.sh`, plus
`APPIMAGE_EXTRACT_AND_RUN=1` where FUSE is missing). For the Arch package, put
the release tarball in `packaging/arch/` and run `makepkg -f` there.

### Cutting a release

```bash
# 1. bump the version in pubspec.yaml (name+build, e.g. 1.0.2+3) and the
#    matching pkgver in packaging/arch/PKGBUILD
# 2. check they agree with the tag you are about to cut
./packaging/check-version.sh v1.0.2
# 3. commit, tag and push both

git commit -am "release 1.0.2"
git tag -a v1.0.2 -m "Photo2PDF 1.0.2"
git push origin main v1.0.2
```

The tag starts `.github/workflows/release.yml`: a `version` job first, then
`linux` (analyze, the tests, the release bundle and the four Linux packages),
`arch` (the PKGBUILD in an Arch container from that tarball) and `windows`,
`macos` and `android` on their own runners. The last job attaches all of it to
the GitHub release with generated notes, plus a `SHA256SUMS` file covering every
asset. A `workflow_dispatch` run builds the same artifacts but skips that last
job, because it only runs for tags.

The `version` job runs `packaging/check-version.sh`, which fails the whole run
when the tag, the `pubspec.yaml` version and the Arch recipe's `pkgver` disagree
— every other job waits on it. Without a tag argument it only compares the two
files, which is what you want on a branch. File names take their version from
`pubspec.yaml`, so that is the one to bump first; the PKGBUILD has to match
because its recipe looks for a tarball with exactly that name.

Android release builds are minified and shrunk by R8
(`android/app/proguard-rules.pro` holds the keep rules — `io.flutter` and the
plugins are reached by name from native code) and carry no native debug symbol
tables (`debugSymbolLevel = "none"`), which in the AAB was the largest single
thing in it: 65 MB became 41 MB. The price is that Play has nothing to
symbolicate a native crash with; set `debugSymbolLevel` to `"symbol_table"` for
a build that needs it, and the tables come back with the size. The per-ABI APKs
barely move either way, because almost all of one is the Dart snapshot and the
PDF engine rather than DEX.

Every action in the workflow is pinned to a commit SHA, so a moved tag cannot
change what a release runs. The `release` job also uses
`actions/attest-build-provenance` to sign a statement that the files came out of
that run; anyone can check a download with
`gh attestation verify <file> -R srynprjl/Photo2PDF`, which does not rely on the
`SHA256SUMS` file sitting next to it. The attestation needs the repository to be
public — on a private one, drop that step.

Android release builds are signed from `android/key.properties` (gitignored;
template in `android/key.properties.example`). In CI it is written from the
`ANDROID_KEYSTORE_BASE64` (`base64 -w0 ~/photo2pdf-upload.jks`),
`ANDROID_STORE_PASSWORD`, `ANDROID_KEY_PASSWORD` and `ANDROID_KEY_ALIAS`
secrets; without them the APK is debug-signed and the job says so in a warning.

## Project layout

```
lib/main.dart                        app entry, starts the PDF engine
lib/src/screens/home_screen.dart     bottom bar: to PDF / to photos
lib/src/screens/converter_screen.dart      photos to PDF
lib/src/screens/pdf_to_images_screen.dart  PDF to photos
lib/src/screens/settings_screen.dart       photo source + save folder
lib/src/screens/camera_screen.dart         taking photos inside the app
lib/src/core/pdf_builder.dart        page layout, compression, PDF assembly
lib/src/core/pdf_encryption.dart     RC4 128-bit password protection
lib/src/services/                    picking, saving, rendering, settings
lib/src/widgets/                     output panel, photo card, empty state, notices
test/                                unit tests and image fixtures
PLAN.md                              scope, milestones, known limitations
```

## How it works

Building runs in an isolate of its own (`pdf_worker.dart`): the photos go across
as bytes, each finished page is reported back as a count, and the finished file
comes back as one buffer. The page callback fires from inside the builder, so
the number on screen is the page that actually exists.

Photos are decoded with the `image` package, EXIF-rotated, and laid out on an
A4/Letter page (or a page cut to the photo's shape) with the `pdf` package's
low-level objects. When the input is a JPEG and compression is Original, its
bytes are embedded untouched, so the PDF is no larger than the photos.

Passwords use the standard security handler's RC4 128-bit path, implemented
directly on the PDF objects because the `pdf` package only exposes an abstract
encryption hook — hence the one `ignore_for_file: implementation_imports`.

The other direction goes through PDFium (the `pdfrx` package): the page is
rendered into a BGRA bitmap at the requested DPI, then encoded as JPEG. PDFium
draws on pdfrx's worker isolate already, so exporting also moved the encode —
the part that used to cost a quarter of a second per A4 page on the UI isolate
— onto an isolate of its own (`page_encoder.dart`), one page at a time.

## Known limitations

- **HEIC and AVIF on the desktop build** cannot be decoded, because Skia has no
  codec for them. On Android the system decodes them normally.
- Drag-to-reorder photos, the desktop file dialogs and the drag & drop gesture
  itself need a real pointer and a display; the drop intake is unit-tested,
  but the drag is not simulated in CI.
- iOS and Windows are untested.

## Privacy

No accounts, no analytics, and photos are read only when you pick them and
written only where you ask.

The one request the app makes is the update check: an unauthenticated `GET` to
`https://api.github.com/repos/srynprjl/Photo2PDF/releases/latest`, with no
parameters, no identifiers and nothing from your photo list. It can fail
(offline, rate limited) without any effect beyond no banner. Turning the phone's
network off silences it entirely.

## License

Photo2PDF is free software under the GNU General Public License, version 3 or
later; the full text is in `LICENSE`. Every package carries it in the place its
system expects: the deb as `/usr/share/doc/photo2pdf/copyright` (with the text
beside it as `LICENSE`), the rpm and the Arch package as
`/usr/share/licenses/photo2pdf/LICENSE`, the tarball at its root, and the
AppImage in `usr/`.
