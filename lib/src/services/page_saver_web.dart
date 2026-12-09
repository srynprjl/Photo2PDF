import 'dart:typed_data';

import 'package:file_saver/file_saver.dart';

import 'page_save_mode.dart';
import 'page_zip.dart';
import 'save_location.dart';

/// Handles the photos of one PDF in the browser.
///
/// A page cannot make a folder, so there are two ways to hand the pages over:
///
/// * [PageSaveMode.zip] (the default) waits for the last page and gives one
///   download, `holiday.zip`, holding `holiday/1.jpg`, `2.jpg` and so on.
/// * [PageSaveMode.files] downloads each page as it is rendered.
///
/// [PageSaveMode.folder] is not offered here; if it is asked for, the zip is
/// used instead.
class PageSaver {
  PageSaver._(this._mode, this._stem)
    : _zip = _mode == PageSaveMode.zip ? PageZip(_stem) : null;

  final PageSaveMode _mode;

  final String _stem;

  /// Set in zip mode only: the pages wait here until the run ends.
  final PageZip? _zip;

  /// Where the photos will go, for the message after the run.
  String get folderLabel => 'your downloads';

  /// The one file a zip run produces, e.g. `holiday.zip`.
  String get fileName => '$_stem.zip';

  /// Names the run. Nothing is written yet.
  static Future<PageSaver> start(
    String sourceName, {
    SaveLocation location = const SaveLocation(),
    PageSaveMode mode = PageSaveMode.zip,
  }) async {
    final PageSaveMode picked = mode == PageSaveMode.folder
        ? PageSaveMode.zip
        : mode;
    return PageSaver._(picked, pdfFolderName(sourceName));
  }

  /// Saves page [number] (counting from 1) and returns where it went.
  Future<String> save(Uint8List bytes, int number) async {
    final String name = '$_stem/${pageFileName(number)}';

    switch (_mode) {
      case PageSaveMode.zip:
      case PageSaveMode.folder:
        _zip!.add(bytes, number);
        return name;

      case PageSaveMode.files:
        await FileSaver.instance.saveFile(
          name: '$number',
          bytes: bytes,
          fileExtension: 'jpg',
          mimeType: MimeType.jpeg,
        );
        return pageFileName(number);
    }
  }

  /// Writes the one zip. One click gives the whole set.
  Future<void> finish() async {
    final PageZip? zip = _zip;
    if (zip == null || zip.isEmpty) {
      return;
    }
    await FileSaver.instance.saveFile(
      name: _stem,
      bytes: zip.encode(),
      fileExtension: 'zip',
      mimeType: MimeType.zip,
    );
  }

  /// The line shown once the run ends.
  String describe(int count) {
    final String photos = count == 1 ? 'photo' : 'photos';
    if (_mode == PageSaveMode.files) {
      return 'Saved $count $photos in $folderLabel';
    }
    return 'Saved $count $photos as $fileName in $folderLabel';
  }
}
