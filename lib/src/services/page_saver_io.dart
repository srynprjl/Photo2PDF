import 'dart:io';
import 'dart:typed_data';

import 'package:file_saver/file_saver.dart';

import '../core/platform_info.dart';
import 'save_location.dart';

/// Writes the photos that come out of one PDF into one folder of their own.
///
/// A document becomes a folder named after it, holding `1.jpg`, `2.jpg` and so
/// on. The folder is fixed when the export starts, so every page of a run lands
/// together, and a second run of the same PDF gets `holiday (2)` rather than
/// mixing with the first.
class PageSaver {
  PageSaver._(this._folder, this._stem, this._label);

  /// `null` on a phone, where the shared Downloads folder is used instead.
  final Directory? _folder;

  final String _stem;

  /// The folder as a person would say it.
  final String _label;

  /// Where the photos will go, for the message after the run.
  String get folderLabel => _label;

  /// Picks the folder for this run.
  static Future<PageSaver> start(
    String sourceName, {
    SaveLocation location = const SaveLocation(),
  }) async {
    final String stem = pdfFolderName(sourceName);

    if (isPhoneOS) {
      return PageSaver._(null, stem, 'Downloads/$androidSaveFolder/$stem');
    }

    final String parent = location.folder ?? defaultSaveFolder();
    await Directory(parent).create(recursive: true);
    final String folder = freeFilePath(
      parent,
      stem,
      isTaken: (String path) => Directory(path).existsSync(),
    );
    final Directory picked = Directory(folder);
    await picked.create(recursive: true);
    return PageSaver._(picked, stem, prettyPath(folder));
  }

  /// Nothing to do: the pages went to the folder as they arrived.
  Future<void> finish() async {}

  /// The line shown once the run ends.
  String describe(int count) {
    final String photos = count == 1 ? 'photo' : 'photos';
    return 'Saved $count $photos in $_label';
  }

  /// Saves page [number] (counting from 1) and returns where it went.
  Future<String> save(Uint8List bytes, int number) async {
    final String fileName = pageFileName(number);

    final Directory? folder = _folder;
    if (folder == null) {
      // Android only lets an app write into its own folder in Downloads
      // without asking, so the pages go under `Photo2PDF/<document>`.
      try {
        final String? path = await FileSaver.instance.saveToDownloads(
          name: '$number',
          bytes: bytes,
          fileExtension: 'jpg',
          mimeType: MimeType.jpeg,
          subfolder: '$androidSaveFolder/$_stem',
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

    final File file = File(
      '${folder.path}${Platform.pathSeparator}$fileName',
    );
    await file.writeAsBytes(bytes, flush: true);
    return prettyPath(file.path);
  }
}
