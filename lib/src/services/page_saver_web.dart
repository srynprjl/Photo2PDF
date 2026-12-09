import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:file_saver/file_saver.dart';

import 'save_location.dart';

/// All the pages of one PDF, handed over as one zip in the browser.
///
/// A page cannot make a folder, and one download per page buries the rest of
/// them in the download list. So the pages wait in memory and leave as a single
/// zip at the end of the run, holding `holiday/1.jpg`, `2.jpg` and so on: the
/// same set a desktop build writes into a folder.
class PageSaver {
  PageSaver._(this._stem);

  final String _stem;

  /// Pages kept until the run ends, in the order they were rendered.
  final Archive _archive = Archive();

  /// Where the photos will go, for the message after the run.
  String get folderLabel => 'your downloads';

  /// The one file the run produces, e.g. `holiday.zip`.
  String get fileName => '$_stem.zip';

  /// Names the run. Nothing is written until the last page is in.
  static Future<PageSaver> start(
    String sourceName, {
    SaveLocation location = const SaveLocation(),
  }) async {
    return PageSaver._(pdfFolderName(sourceName));
  }

  /// Keeps page [number] (counting from 1) inside the zip.
  Future<String> save(Uint8List bytes, int number) async {
    final String name = '$_stem/${pageFileName(number)}';
    // A JPEG is already compressed, so the zip stores it as it is. Deflating
    // again would spend seconds of the tab's time to save almost nothing.
    final ArchiveFile entry = ArchiveFile.bytes(name, bytes);
    entry.compression = CompressionType.none;
    _archive.addFile(entry);
    return name;
  }

  /// Writes the zip. One click gives the whole set.
  Future<void> finish() async {
    if (_archive.files.isEmpty) {
      return;
    }
    // JPEGs are already compressed, so the zip only has to pack them.
    final Uint8List zipped = Uint8List.fromList(ZipEncoder().encode(_archive));
    await FileSaver.instance.saveFile(
      name: _stem,
      bytes: zipped,
      fileExtension: 'zip',
      mimeType: MimeType.zip,
    );
  }

  /// The line shown once the run ends.
  String describe(int count) {
    final String photos = count == 1 ? 'photo' : 'photos';
    return 'Saved $count $photos as $fileName in $folderLabel';
  }
}
