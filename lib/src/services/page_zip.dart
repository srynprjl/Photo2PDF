import 'dart:typed_data';

import 'package:archive/archive.dart';

import 'save_location.dart';

/// The pages of one PDF packed into one zip, named after that PDF.
///
/// The archive holds `holiday/1.jpg`, `2.jpg` and so on, so unpacking it gives
/// the same folder a desktop build writes. It lives in memory until the run
/// ends, which is why the browser and the zip mode of the desktop build share
/// this one class.
class PageZip {
  PageZip(this.stem);

  /// The document name without its extension, e.g. `holiday`.
  final String stem;

  final Archive _archive = Archive();

  /// `holiday.zip`.
  String get fileName => '$stem.zip';

  bool get isEmpty => _archive.files.isEmpty;

  /// Adds page [number], counting from 1.
  void add(Uint8List bytes, int number) {
    final ArchiveFile entry = ArchiveFile.bytes(
      '$stem/${pageFileName(number)}',
      bytes,
    );
    // A JPEG is already compressed, so it is stored as it is: deflating it
    // again would spend time to save almost nothing.
    entry.compression = CompressionType.none;
    _archive.addFile(entry);
  }

  /// The finished zip.
  Uint8List encode() => Uint8List.fromList(ZipEncoder().encode(_archive));
}
