import 'dart:typed_data';

import 'package:file_saver/file_saver.dart';

import 'save_location.dart';
import 'save_result.dart';

/// The browser has one place to put a file: the download it starts. There is no
/// folder to choose and no dialog, so [location] is ignored apart from the name.
class PdfSaver {
  PdfSaver._();

  static Future<SaveResult> save(
    Uint8List bytes,
    String fileName, {
    SaveLocation location = const SaveLocation(),
  }) async {
    final String stem = fileName.toLowerCase().endsWith('.pdf')
        ? fileName.substring(0, fileName.length - 4)
        : fileName;

    final String saved = await FileSaver.instance.saveFile(
      name: stem,
      bytes: bytes,
      fileExtension: 'pdf',
      mimeType: MimeType.custom,
      customMimeType: 'application/pdf',
    );
    return SaveResult(path: saved, displayPath: '$stem.pdf');
  }
}
