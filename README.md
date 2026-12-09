<div align="center">
  <img src="logo.png" alt="Photo2PDF logo" width="160">

  <h1>Photo2PDF</h1>

  <p><strong>Turn photos into one PDF. Turn a PDF back into photos.</strong></p>

  <p>
    Android · Windows · macOS · Linux · Web<br>
    No account. No uploads. Everything runs on your device.
  </p>

  <p>
    <a href="https://github.com/srynprjl/Photo2PDF/releases/latest"><strong>Download the latest release</strong></a>
    ·
    <a href="https://github.com/srynprjl/Photo2PDF/issues">Report a bug</a>
  </p>
</div>

---

## Screenshots

<p align="center">
  <img src="docs/screenshots/photos-to-pdf.png" alt="Photos to PDF: two photos in the list, with page size, orientation, margin and compression on the right" width="440">
  <br>
  <em>Photos to PDF — arrange the photos, then choose the page and the quality.</em>
</p>

<p align="center">
  <img src="docs/screenshots/pdf-to-photos.png" alt="PDF to photos: a chosen PDF, a page range and a resolution" width="380">
  <br>
  <em>PDF to photos — pick pages, pick a resolution, save one JPEG per page.</em>
</p>

## What it does

**Photos → one PDF.** Pick photos from the gallery, the file browser or the camera, drop them on the window, put them in order, and export one PDF. JPG, PNG, WebP, BMP, HEIC, TIFF and GIF work, as far as the platform can decode them.

- **Page setup:** A4, A5, Letter or a page the shape of the photo, with auto, vertical or horizontal orientation.
- **Placement:** fit the whole photo, or fill the page and crop the edges. Margin from 0 to 30 mm.
- **Quality:** Original keeps the JPEG bytes untouched; Balanced and Small shrink the photos.
- **Rotate and reorder:** turn a sideways shot a quarter turn, drag rows to change the page order.
- **Password:** lock the PDF with a password that is never saved.
- **Good defaults:** EXIF rotation is applied, and the file name is made unique instead of overwriting.

**PDF → photos.** Choose a PDF, choose pages (`1-3`, `2,5`, `1-3,7`), choose 150, 200 or 300 DPI, and get one JPEG per page. The pages land in a folder named after the PDF, as `1.jpg`, `2.jpg`, `3.jpg` and so on; a second run of the same PDF gets `holiday (2)`. Locked PDFs ask for their password once; it stays in memory only.

**Nothing leaves the machine.** There is no server in the path, for either direction.

## The web version

The same app runs in a browser tab:

```bash
flutter build web --release   # written to build/web
```

Serve that folder from any static web server. No backend is needed, and a tab that has loaded keeps working without a network.

What is different on the web, because a page has no file system of its own:

- Every PDF is a normal download. There is no folder to choose.
- The photos of a PDF arrive as one zip, holding `holiday/1.jpg`, `2.jpg` and so on, so one download gives the whole set.
- The picked photo list lives in memory for the open tab only.
- Photos are built on the page's own thread, because browsers have no isolates. The build gives the screen a turn between steps, so the progress bar keeps moving, and the panel says the tab is busy while it works.
- The camera button is for phones, not the browser.
- No update check: a served page is always the newest version.

## Get it

| Platform | How |
|---|---|
| Android | APK from the [latest release](https://github.com/srynprjl/Photo2PDF/releases/latest) |
| Windows | ZIP from the [latest release](https://github.com/srynprjl/Photo2PDF/releases/latest), then run the executable |
| macOS | ZIP from the [latest release](https://github.com/srynprjl/Photo2PDF/releases/latest), then move `photo2pdf.app` to Applications |
| Linux | `tar.gz`, `.deb`, `.rpm`, Arch package or AppImage from the [latest release](https://github.com/srynprjl/Photo2PDF/releases/latest) |
| Web | Build it yourself (above), or serve the `build/web` folder |
| From source | `flutter run`, after `flutter pub get` (see below) |

Every release is listed with a `SHA256SUMS` file. To check a download:

```bash
sha256sum -c SHA256SUMS
```

Arch Linux users can also install from the AUR:

```bash
yay -S photo2pdf-bin
```

## Where files go

| Platform | PDFs land in |
|---|---|
| Android | `Downloads/Photo2PDF` |
| Windows, macOS, Linux | `~/Downloads/Photo2PDF`, or `~/Documents/Photo2PDF` when there is no Downloads folder |
| Web | The browser's downloads folder (page photos arrive as one `holiday.zip`, or as `1.jpg`, `2.jpg`, … if you pick that) |

Photos from a PDF go into a folder named after that PDF, inside the folder above: `Downloads/Photo2PDF/holiday/1.jpg`, `2.jpg`, and so on. **Save as** on the PDF to photos screen offers three ways to hand them over:

- **One zip**: a single `holiday.zip` holding `holiday/1.jpg`, `2.jpg` and so on. This is the web default.
- **A folder**: the numbered photos in a folder named after the PDF. This is the default on a computer and a phone.
- **One file each**: `1.jpg`, `2.jpg` and so on, side by side in the save folder, and for a browser one download per page.

A browser cannot make a folder, so the web build offers the zip and the single files only.

You can choose another folder, or ask the app for a destination on every save. Page size, orientation, fit or fill, margin, compression and the photo source are remembered between launches. The current photo list is kept in the app's own folder, not in your gallery, and is cleared with **Clear all**.

## Build from source

```bash
git clone https://github.com/srynprjl/Photo2PDF.git
cd Photo2PDF
flutter pub get
flutter run
```

Flutter **3.50 or newer** is needed. Android builds need the Android SDK; Linux builds need Clang, CMake, Ninja and GTK 3. The PDF engine ships as a Flutter package, so nothing extra has to be installed.

```bash
flutter build apk --release      # Android
flutter build linux --release    # Linux
flutter build windows --release  # Windows
flutter build macos --release    # macOS
flutter build web --release      # Web
```

The Android build needs an SDK with a platform, build-tools, the NDK and accepted licences. If `flutter build apk` cannot find one, it stops with a message that names the missing piece instead of a licence traceback. Two scripts help:

```bash
./packaging/android/setup-sdk.sh .toolchain/android-sdk   # install, once
./packaging/android/build-apk.sh --release               # build with that SDK
```

The setup script reads the platform and NDK versions from the Flutter in your PATH, so they match the Gradle files. The build script picks a complete SDK from `.toolchain/android-sdk`, `ANDROID_HOME`, `ANDROID_SDK_ROOT`, `~/Android/Sdk` or `/opt/android-sdk`, and sets `ANDROID_HOME` for its own run only. Neither script changes `flutter config`.

Checks:

```bash
flutter analyze
flutter test
```

## F-Droid

The store listing lives in `fastlane/metadata/android/`, in the layout F-Droid reads: the title, the short and long description, the changelog per version code, the icon, the feature graphic and the phone screenshots. Change those files, not a store form.

The app is free software, has no tracking, no ads and no non-free dependencies, and it asks for no storage permission: photos come in through the system picker, and the PDF goes out through the system save dialog. Backups of the app's own data are off, and cleartext traffic is refused.

F-Droid builds the APK from source without the `libapp.so` blobs of a fat release, and it must not offer an update of itself. Build the store flavour with the flag that turns the in-app update check off:

```bash
flutter build apk --release --dart-define=FDROID=true
```

A release APK for the store keeps the same version code as the tag, so tag and `pubspec.yaml` must agree. The changelog file is named after the Android version code: version `1.1.0+3` reads `fastlane/metadata/android/en-US/changelogs/3.txt`.

## Releases

Tags that start with `v` start the workflow in [`.github/workflows/release.yml`](.github/workflows/release.yml). It checks that the tag, `pubspec.yaml` and the Arch `PKGBUILD` agree, runs the analysis and the tests, builds every platform, and attaches the artifacts with `SHA256SUMS` to the GitHub release. The artifacts carry a build provenance attestation, and the actions are pinned by commit SHA.

To cut a release, move the version in `pubspec.yaml` and `packaging/arch/PKGBUILD`, then:

```bash
./packaging/check-version.sh v1.0.2
git commit -am "release 1.0.2"
git tag -a v1.0.2 -m "Photo2PDF 1.0.2"
git push origin main v1.0.2
```

Android signing is read from `android/key.properties` (see [`android/key.properties.example`](android/key.properties.example)); CI reads the same values from repository secrets. Without them the APK is debug-signed.

## Project layout

```text
lib/
├── main.dart
└── src/
    ├── core/          # PDF building, encryption, image handling
    ├── models/        # The photo list model
    ├── screens/       # Converter, PDF to photos, settings, camera
    ├── services/      # Picking, saving, rendering, settings, updates
    └── widgets/       # List rows, panels, banners
test/                  # Unit tests and image fixtures
web/                   # Web page, manifest and icons
packaging/             # Arch, Debian, RPM and AppImage builders
docs/screenshots/      # Images used above
fastlane/              # F-Droid listing: text, icon, graphics, screenshots
```

Some services have a native half and a browser half, chosen at build time (`*_io.dart` and `*_web.dart`), so the web build never touches `dart:io`.

## How it works

- Photos are read with the `image` package. EXIF rotation is baked into the pixels before they go in, because PDF viewers ignore it.
- With **Original** quality, JPEG bytes are embedded as they are; other formats are rasterised at 300 DPI.
- On a phone or a desktop, the PDF is built in a background isolate and reports the page count as it goes. In a browser it is built on the page, one page at a time.
- PDF to photos uses PDFium through `pdfrx`: pages are rendered at the chosen DPI and encoded as JPEG one at a time.

## Limits

- HEIC and AVIF need a platform decoder. Android and the browser can decode them; the desktop build cannot, and reports the file as unsupported.
- A browser tab builds a long document slowly and stays busy while it does; keep the tab open.
- Drag and drop on the desktop needs a graphical session, which CI cannot simulate, so that path is tested by hand.
- Windows artifacts are built by CI but the platform is not regularly tested.

## License

Photo2PDF is free software under the **GNU General Public License v3.0 or later**. See [`LICENSE`](LICENSE).
