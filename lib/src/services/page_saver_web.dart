import 'dart:typed_data';

import 'package:file_saver/file_saver.dart';

import 'save_location.dart';

/// Each page becomes its own download in the browser.
class PageSaver {
  PageSaver._();

  /// Saves one JPEG and returns the location as a person would say it.
  static Future<String> save(
    Uint8List bytes,
    String fileName, {
    SaveLocation location = const SaveLocation(),
  }) async {
    final String stem = fileName.replaceFirst(
      RegExp(r'\.jpg$', caseSensitive: false),
      '',
    );
    await FileSaver.instance.saveFile(
      name: stem,
      bytes: bytes,
      fileExtension: 'jpg',
      mimeType: MimeType.jpeg,
    );
    return 'your downloads ($fileName)';
  }
}
