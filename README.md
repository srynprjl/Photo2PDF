<div align="center">
  <img src="logo.png" alt="Photo2PDF logo" width="180">

  <h1>Photo2PDF</h1>

  <p><strong>Turn photos into clean PDFs — and PDFs back into photos.</strong></p>

  <p>
    <a href="https://github.com/srynprjl/Photo2PDF/releases/latest">Download the latest release</a>
    ·
    <a href="https://github.com/srynprjl/Photo2PDF/issues">Report a bug</a>
    ·
    <a href="https://github.com/srynprjl/Photo2PDF/releases">All releases</a>
  </p>
</div>

Photo2PDF is an offline photo and PDF converter for Android, desktop and the web. Combine photos into a single PDF, or export PDF pages as individual JPEG images. Files are processed locally on your device — the web build works in the browser and sends no photo anywhere.

## Features

### Photos to PDF

Select images from your gallery, file browser, or camera, arrange them in the order you want, and export them as one PDF.

- **Broad image support:** JPEG, PNG, WebP, BMP, HEIC, TIFF, and GIF, subject to the codecs available on the platform.
- **Camera capture:** take photos inside the app and add them to the current selection.
- **Reorder pages:** arrange selected photos before creating the PDF.
- **Drag and drop:** add files by dropping them onto the desktop window, or onto the page in a browser.
- **Rotate photos:** turn a sideways shot a quarter turn before it goes in.
- **Page formats:** A4, A5, Letter, or Fit image.
- **Orientation:** Auto, Vertical, or Horizontal.
- **Image placement:** Fit preserves the whole image; Fill covers the page and crops the edges when necessary.
- **Margins:** configurable from 0 to 30 mm for fixed page sizes.
- **Compression:** Original, Balanced, or Small.
- **Password protection:** optionally protect the generated PDF with a password.
- **EXIF orientation:** phone photos are automatically rotated to their intended orientation.
- **Safe filenames:** suggested output names are made unique instead of silently overwriting an existing file.
- **Recoverable selection:** the app saves the current photo selection locally, so it can be restored after an interruption.

### PDF to photos

Choose a PDF, select the pages you want, and export them as JPEG images.

- **Password-protected PDFs:** enter the document password to continue. The password is kept in memory for that document only.
- **Page selection:** export the whole document or specify pages and ranges, such as `1-3`, `2,5`, or `1-3,7`.
- **Resolution:** choose 150, 200, or 300 DPI (200 DPI by default).
- **Incremental processing:** pages are rendered, encoded, and saved one at a time to keep memory use manageable.
- **Predictable filenames:** exported pages are named with the source PDF name and page number.

### Designed to stay responsive

Conversion work runs away from the UI thread. Progress is reported as pages are processed, so the interface remains responsive during larger jobs.

### In the browser

The same app runs as a web page. Photos are picked from the device or dropped on the page, the PDF is built in the tab, and the browser downloads the result.

Dropping works as it does on desktop: drag photos from the file manager onto the page and they join the list, in the order they are dropped.

- **No upload:** the photos and the PDF stay on the user's machine.
- **No install:** open the page and work.
- **Same output controls:** page size, orientation, margins, compression and password.

A few things are different in a browser, because a page has no file system of its own:

- Every PDF and every photo is a normal download; there is no folder to choose.
- The camera button is for phones only.
- The saved photo selection lives in memory for the open tab only.
- The update check is not run, since a page is always the newest version.
- PDF work runs on the page's own thread, because the browser has no isolates. The build gives the screen a turn before each page, and again between a photo's decode and its encode, so the progress bar keeps moving and the page still answers. While it runs, the panel says that the tab is busy and asks the user to keep it open.

## Screenshots

<p align="center">
  <img src="docs/screenshots/photos-to-pdf.png" alt="Photos to PDF screen" width="300">
  &nbsp;&nbsp;
  <img src="docs/screenshots/pdf-to-photos.png" alt="PDF to photos screen" width="300">
</p>

## Downloads

Download the latest version from **[GitHub Releases](https://github.com/srynprjl/Photo2PDF/releases/latest)**. The links below point directly to the assets published for the current latest release (`v1.0.1`). When a new version is published, use the release page to get its corresponding files.

| Platform | Asset | Download |
|---|---|---|
| Android | `Photo2PDF-1.0.1-android.apk` | [Download APK](https://github.com/srynprjl/Photo2PDF/releases/latest/download/Photo2PDF-1.0.1-android.apk) |
| Windows (x64) | `Photo2PDF-1.0.1-windows-x64.zip` | [Download ZIP](https://github.com/srynprjl/Photo2PDF/releases/latest/download/Photo2PDF-1.0.1-windows-x64.zip) |
| macOS | `Photo2PDF-1.0.1-macos.zip` | [Download ZIP](https://github.com/srynprjl/Photo2PDF/releases/latest/download/Photo2PDF-1.0.1-macos.zip) |
| Linux (portable) | `photo2pdf-1.0.1-linux-x86_64.tar.gz` | [Download tar.gz](https://github.com/srynprjl/Photo2PDF/releases/latest/download/photo2pdf-1.0.1-linux-x86_64.tar.gz) |
| Debian / Ubuntu | `photo2pdf_1.0.1_amd64.deb` | [Download DEB](https://github.com/srynprjl/Photo2PDF/releases/latest/download/photo2pdf_1.0.1_amd64.deb) |
| Fedora / RPM-based | `photo2pdf-1.0.1-1.x86_64.rpm` | [Download RPM](https://github.com/srynprjl/Photo2PDF/releases/latest/download/photo2pdf-1.0.1-1.x86_64.rpm) |
| Arch Linux | `photo2pdf-bin-1.0.1-1-x86_64.pkg.tar.zst` | [Download package](https://github.com/srynprjl/Photo2PDF/releases/latest/download/photo2pdf-bin-1.0.1-1-x86_64.pkg.tar.zst) |
| Linux (AppImage) | `Photo2PDF-1.0.1-x86_64.AppImage` | [Download AppImage](https://github.com/srynprjl/Photo2PDF/releases/latest/download/Photo2PDF-1.0.1-x86_64.AppImage) |
| Checksums | `SHA256SUMS` | [Download checksums](https://github.com/srynprjl/Photo2PDF/releases/latest/download/SHA256SUMS) |

> **Note:** The filenames above follow the artifact naming documented by the release workflow. If an asset is not present in a particular release, open the [latest release page](https://github.com/srynprjl/Photo2PDF/releases/latest) to see the assets actually attached to it.

### Arch Linux (AUR)

If the AUR package has been published, install it with an AUR helper:

```bash
# yay
yay -S photo2pdf-bin

# paru
paru -S photo2pdf-bin
```

You can also view the package on the [Arch User Repository (AUR)](https://aur.archlinux.org/packages/photo2pdf-bin).

To install the package built by the GitHub release workflow directly, download the Arch package above and install it with pacman:

```bash
sudo pacman -U photo2pdf-bin-1.0.1-1-x86_64.pkg.tar.zst
```

### Verify downloads

The release includes a `SHA256SUMS` file. Download it alongside the asset, then run this command from the directory containing both files:

```bash
sha256sum -c SHA256SUMS
```

### Other installation methods

- **Windows:** Extract the ZIP archive and run the application executable.
- **macOS:** Extract the ZIP archive and move `photo2pdf.app` to Applications.
- **Linux portable:** Extract the tarball and run `./photo2pdf`.
- **Debian / Ubuntu:** Install the `.deb` with your package manager.
- **Fedora / RPM-based:** Install the `.rpm` with your package manager.
- **AppImage:** Make the file executable (`chmod +x Photo2PDF-*.AppImage`) and run it.

## Where your files are saved

| Platform | Default output folder |
|---|---|
| Android | `Downloads/Photo2PDF` |
| Linux desktop | `~/Downloads/Photo2PDF`, falling back to `~/Documents/Photo2PDF` |
| Web | The browser's downloads folder |

You can choose another folder or ask the app to prompt for a destination each time. The current photo selection is stored in the app's private support directory, not in your gallery. It is cleared when you clear the selection or choose **Start fresh**.

Settings such as the save folder, photo source, page size, orientation, fit/fill mode, margins, and compression are remembered between launches.

## Build from source

Photo2PDF is built with Flutter and Material 3.

### Requirements

- Flutter **3.50 or newer**
- Android SDK for Android builds
- For Linux desktop: Clang, CMake, Ninja, and GTK 3
- The PDF engine ships its required binaries through its Flutter package; no separate PDF engine installation is needed.

### Get started

```bash
git clone https://github.com/srynprjl/Photo2PDF.git
cd Photo2PDF

flutter pub get
flutter run
```

### Build

```bash
# Android
flutter build apk --release

# Linux
flutter build linux --release

# Windows
flutter build windows --release

# macOS
flutter build macos --release

# Web
flutter build web --release
```

The web build is written to `build/web`. Serve that folder from any static web server; the app needs HTTPS for picking files out of some phone galleries, and no server-side code.

### Run checks

```bash
flutter analyze
flutter test
```

The project README currently documents 88 tests; check the test output for the count in your checkout.

## How releases are built

Releases are created from version tags matching `v*` and automated through [`.github/workflows/release.yml`](.github/workflows/release.yml).

The workflow:

1. Checks that the tag, `pubspec.yaml` version, and Arch package version agree.
2. Runs Flutter analysis and the test suite.
3. Builds the Linux release bundle and Linux package formats.
4. Builds the Windows, macOS, and Android artifacts on their respective runners.
5. Attaches the generated artifacts and `SHA256SUMS` to the GitHub release.

To prepare a release, update the version in `pubspec.yaml` and the matching `pkgver` in `packaging/arch/PKGBUILD`. Then validate the version before tagging:

```bash
./packaging/check-version.sh v1.0.2

git commit -am "release 1.0.2"
git tag -a v1.0.2 -m "Photo2PDF 1.0.2"
git push origin main v1.0.2
```

Use the version you are actually releasing in place of `1.0.2`.

Android release signing is configured through `android/key.properties` (see [`android/key.properties.example`](android/key.properties.example)). CI reads the signing configuration from repository secrets. If those secrets are not configured, the workflow warns that the APK is debug-signed.

## Project structure

```text
lib/
├── main.dart
└── src/
    ├── screens/       # Main, conversion, PDF export, settings, and camera screens
    ├── core/          # PDF creation and encryption
    ├── services/      # File picking, saving, rendering, and settings
    └── widgets/       # Reusable interface components
test/                  # Unit tests and image fixtures
packaging/
├── arch/              # Arch Linux PKGBUILD
└── linux/             # Linux package builders and shared packaging helpers
docs/screenshots/      # README screenshots
```

## Implementation notes

- Photos are decoded with the `image` package, EXIF orientation is applied, and pages are assembled with the `pdf` package.
- With **Original** compression, JPEG image bytes are embedded without re-encoding. Other image formats are converted as needed.
- PDF creation runs in a background isolate and reports page progress.
- PDF-to-image conversion uses PDFium through `pdfrx`. Pages are rendered at the selected DPI and encoded as JPEG one at a time.

## Known limitations

- HEIC and AVIF decoding is not available in the desktop build because the bundled Skia codec does not support those formats. Android uses the platform decoder where available.
- Desktop drag-and-drop, drag-to-reorder, and file dialogs require a graphical session and pointer input; these interactions are not fully simulated in CI.
- iOS and Windows are currently listed as untested in the project notes. Windows release artifacts are produced by CI, but that does not imply full platform testing.

## Privacy

Photo2PDF does not require an account and does not upload your photos or PDFs to a conversion server. Files are read when you select them and written to the destination you choose. Conversion is performed on-device.

## License

Photo2PDF is free software licensed under the **GNU General Public License v3.0 or later**. See [`LICENSE`](LICENSE) for the full license text.
