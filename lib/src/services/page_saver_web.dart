import 'dart:typed_data';

import 'package:file_saver/file_saver.dart';

import 'save_location.dart';

/// Each page becomes its own download in the browser.
///
/// A page cannot make a folder, so the pages arrive as `1.jpg`, `2.jpg` and so
/// on, in the browser's downloads folder. The document name is still used for
/// the message, so it is clear which PDF the run belonged to.
class PageSaver {
  PageSaver._(this._stem);

  final String _stem;

  /// Where the photos will go, for the message after the run.
  String get folderLabel => 'your downloads';

  /// Names the run. Nothing is written until the first page arrives.
  static Future<PageSaver> start(
    String sourceName, {
    SaveLocation location = const SaveLocation(),
  }) async {
    return PageSaver._(pdfFolderName(sourceName));
  }

  /// Saves page [number] (counting from 1) and returns where it went.
  Future<String> save(Uint8List bytes, int number) async {
    await FileSaver.instance.saveFile(
      name: '$number',
      bytes: bytes,
      fileExtension: 'jpg',
      mimeType: MimeType.jpeg,
    );
    return '$_stem/${pageFileName(number)}';
  }
}
