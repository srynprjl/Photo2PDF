import 'dart:io';
import 'dart:typed_data';

import 'package:file_saver/file_saver.dart';

import '../core/platform_info.dart';
import 'page_save_mode.dart';
import 'page_zip.dart';
import 'save_location.dart';

/// Writes the photos that come out of one PDF.
///
/// The run is fixed when it starts, so every page of one export lands together
/// and a second export of the same PDF does not overwrite the first. There are
/// three ways to hand the pages over, chosen by the person:
///
/// * [PageSaveMode.folder] writes `holiday/1.jpg`, `2.jpg` and so on.
/// * [PageSaveMode.zip] writes one `holiday.zip` holding that same folder.
/// * [PageSaveMode.files] writes `1.jpg`, `2.jpg` and so on, side by side,
///   without a folder of their own.
class PageSaver {
  PageSaver._(this.mode, this._stem, this._directory, this._label);

  final PageSaveMode mode;

  final String _stem;

  /// Where the files go, or `null` on a phone, which writes to Downloads.
  final Directory? _directory;

  /// That place as a person would say it.
  final String _label;

  /// Set in zip mode only: the pages wait here until the run ends.
  late final PageZip? _zip = mode == PageSaveMode.zip
      ? PageZip(_stem)
      : null;

  /// Where the photos will go, for the message after the run.
  String get folderLabel => _label;

  /// Picks the place for this run and names it.
  static Future<PageSaver> start(
    String sourceName, {
    SaveLocation location = const SaveLocation(),
    PageSaveMode mode = PageSaveMode.folder,
  }) async {
    final String stem = pdfFolderName(sourceName);

    if (isPhoneOS) {
      // Android only lets an app write into its own folder in Downloads
      // without asking, so every mode writes under `Photo2PDF`.
      final String label = mode == PageSaveMode.folder
          ? 'Downloads/$androidSaveFolder/$stem'
          : 'Downloads/$androidSaveFolder';
      return PageSaver._(mode, stem, null, label);
    }

    final String parent = location.folder ?? defaultSaveFolder();
    await Directory(parent).create(recursive: true);

    if (mode == PageSaveMode.folder) {
      final String folder = freeFilePath(
        parent,
        stem,
        isTaken: (String path) => Directory(path).existsSync(),
      );
      final Directory picked = Directory(folder);
      await picked.create(recursive: true);
      return PageSaver._(mode, stem, picked, prettyPath(folder));
    }

    return PageSaver._(mode, stem, Directory(parent), prettyPath(parent));
  }

  /// Saves page [number] (counting from 1) and returns where it went.
  Future<String> save(Uint8List bytes, int number) async {
    final String fileName = pageFileName(number);

    switch (mode) {
      case PageSaveMode.zip:
        _zip!.add(bytes, number);
        return '$_stem/$fileName';

      case PageSaveMode.folder:
        final Directory? folder = _directory;
        if (folder == null) {
          return _saveToPhone(bytes, number, subfolder: '$androidSaveFolder/$_stem');
        }
        final File file = File(_join(folder.path, fileName));
        await file.writeAsBytes(bytes, flush: true);
        return prettyPath(file.path);

      case PageSaveMode.files:
        final Directory? folder = _directory;
        if (folder == null) {
          return _saveToPhone(bytes, number, subfolder: androidSaveFolder);
        }
        // An earlier run may have left a `1.jpg` behind; this one does not
        // overwrite it.
        final String path = freeFilePath(
          folder.path,
          fileName,
          isTaken: (String candidate) => File(candidate).existsSync(),
        );
        await File(path).writeAsBytes(bytes, flush: true);
        return prettyPath(path);
    }
  }

  /// Writes the one zip, once every page is in.
  Future<void> finish() async {
    final PageZip? zip = _zip;
    if (zip == null || zip.isEmpty) {
      return;
    }

    final Uint8List bytes = zip.encode();
    final Directory? folder = _directory;
    if (folder == null) {
      try {
        final String? path = await FileSaver.instance.saveToDownloads(
          name: _stem,
          bytes: bytes,
          fileExtension: 'zip',
          mimeType: MimeType.zip,
          subfolder: androidSaveFolder,
        );
        if (path != null && path.isNotEmpty) {
          return;
        }
      } on Exception {
        // Fall through to the app's own folder rather than losing the run.
      }
      await FileSaver.instance.saveFile(
        name: _stem,
        bytes: bytes,
        fileExtension: 'zip',
        mimeType: MimeType.zip,
      );
      return;
    }

    final String path = freeFilePath(
      folder.path,
      zip.fileName,
      isTaken: (String candidate) => File(candidate).existsSync(),
    );
    await File(path).writeAsBytes(bytes, flush: true);
  }

  /// The line shown once the run ends.
  String describe(int count) {
    final String photos = count == 1 ? 'photo' : 'photos';
    if (mode == PageSaveMode.zip) {
      return 'Saved $count $photos as ${_zip!.fileName} in $_label';
    }
    return 'Saved $count $photos in $_label';
  }

  /// A phone has no folder of its own: the pages go to the shared Downloads.
  Future<String> _saveToPhone(
    Uint8List bytes,
    int number, {
    required String subfolder,
  }) async {
    final String fileName = pageFileName(number);
    try {
      final String? path = await FileSaver.instance.saveToDownloads(
        name: '$number',
        bytes: bytes,
        fileExtension: 'jpg',
        mimeType: MimeType.jpeg,
        subfolder: subfolder,
      );
      if (path != null && path.isNotEmpty) {
        return '$_label/$fileName';
      }
    } on Exception {
      // Fall through to the app's own folder rather than losing the page.
    }

    await FileSaver.instance.saveFile(
      name: '$number',
      bytes: bytes,
      fileExtension: 'jpg',
      mimeType: MimeType.jpeg,
    );
    return fileName;
  }

  static String _join(String folder, String name) =>
      '$folder${Platform.pathSeparator}$name';
}
