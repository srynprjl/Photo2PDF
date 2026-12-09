import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:photo2pdf/src/services/page_saver.dart';
import 'package:photo2pdf/src/services/pdf_saver.dart';
import 'package:photo2pdf/src/services/save_location.dart';

void main() {
  group('defaultSaveFolderFor', () {
    test('prefers Downloads', () {
      expect(
        defaultSaveFolderFor('/home/me', hasDownloads: true),
        '/home/me/Downloads/Photo2PDF',
      );
    });

    test('falls back to Documents', () {
      expect(
        defaultSaveFolderFor('/home/me', hasDownloads: false),
        '/home/me/Documents/Photo2PDF',
      );
    });

    test('uses the platform separator', () {
      expect(
        defaultSaveFolderFor(r'C:\Users\me', hasDownloads: true, separator: r'\'),
        r'C:\Users\me\Downloads\Photo2PDF',
      );
    });
  });

  group('freeFilePath', () {
    test('keeps the name when it is free', () {
      expect(
        freeFilePath('/tmp/pdf', 'scan.pdf', isTaken: (_) => false),
        '/tmp/pdf/scan.pdf',
      );
    });

    test('counts up instead of overwriting', () {
      final Set<String> taken = <String>{'/tmp/pdf/scan.pdf', '/tmp/pdf/scan (2).pdf'};
      expect(
        freeFilePath('/tmp/pdf', 'scan.pdf', isTaken: taken.contains),
        '/tmp/pdf/scan (3).pdf',
      );
    });

    test('keeps the extension it was given', () {
      expect(
        freeFilePath(
          '/tmp/pdf',
          'scan-page-2.jpg',
          isTaken: (String path) => path == '/tmp/pdf/scan-page-2.jpg',
        ),
        '/tmp/pdf/scan-page-2 (2).jpg',
      );
    });
  });

  group('pdfFolderName', () {
    test('names the folder after the PDF', () {
      expect(pdfFolderName('holiday.pdf'), 'holiday');
    });

    test('drops characters a file system may refuse', () {
      expect(pdfFolderName('2026/notes: final.pdf'), '2026_notes_ final');
    });

    test('falls back when there is no name left', () {
      expect(pdfFolderName('.pdf'), 'pages');
    });
  });

  group('pageFileName', () {
    test('counts the pages from one', () {
      expect(pageFileName(1), '1.jpg');
      expect(pageFileName(12), '12.jpg');
    });
  });

  test('prettyPath hides the home folder', () {
    expect(
      prettyPath('/home/me/Downloads/Photo2PDF/x.pdf', home: '/home/me'),
      '~/Downloads/Photo2PDF/x.pdf',
    );
    expect(prettyPath('/sdcard/x.pdf', home: '/home/me'), '/sdcard/x.pdf');
  });

  group('saveLocationLabel', () {
    test('names the android folder', () {
      expect(
        saveLocationLabel(const SaveLocation(), android: true),
        'Downloads/Photo2PDF',
      );
    });

    test('names the desktop folder', () {
      expect(
        saveLocationLabel(
          const SaveLocation(folder: '/home/me/Documents/PDFs'),
          android: false,
        ),
        '/home/me/Documents/PDFs',
      );
    });

    test('says so when the dialog is used', () {
      expect(
        saveLocationLabel(
          const SaveLocation(askEveryTime: true),
          android: true,
        ),
        'Ask every time',
      );
    });
  });

  group('PageSaver writes a folder of pages', () {
    late Directory temp;

    setUp(() async {
      temp = await Directory.systemTemp.createTemp('photo2pdf_pages');
    });

    tearDown(() async {
      await temp.delete(recursive: true);
    });

    test('puts numbered photos in a folder named after the PDF', () async {
      final PageSaver saver = await PageSaver.start(
        'holiday.pdf',
        location: SaveLocation(folder: temp.path),
      );

      await saver.save(Uint8List.fromList(<int>[1]), 1);
      await saver.save(Uint8List.fromList(<int>[2]), 2);

      final Directory folder = Directory('${temp.path}/holiday');
      expect(folder.existsSync(), isTrue);
      expect(
        folder.listSync().map((FileSystemEntity e) => e.uri.pathSegments.last).toList()
          ..sort(),
        <String>['1.jpg', '2.jpg'],
      );
      expect(File('${temp.path}/holiday/2.jpg').readAsBytesSync(), <int>[2]);
    });

    test('zip mode writes one zip holding the numbered photos', () async {
      final PageSaver saver = await PageSaver.start(
        'holiday.pdf',
        location: SaveLocation(folder: temp.path),
        mode: PageSaveMode.zip,
      );

      await saver.save(Uint8List.fromList(<int>[1]), 1);
      await saver.save(Uint8List.fromList(<int>[2]), 2);
      expect(Directory('${temp.path}/holiday').existsSync(), isFalse);

      await saver.finish();

      final File zip = File('${temp.path}/holiday.zip');
      expect(zip.existsSync(), isTrue);
      final Archive archive = ZipDecoder().decodeBytes(
        zip.readAsBytesSync(),
      );
      expect(
        archive.files
            .map((ArchiveFile file) => file.name)
            .toList(),
        <String>['holiday/1.jpg', 'holiday/2.jpg'],
      );
      expect(archive.files.first.content, <int>[1]);
    });

    test('files mode writes the pages side by side', () async {
      final PageSaver saver = await PageSaver.start(
        'holiday.pdf',
        location: SaveLocation(folder: temp.path),
        mode: PageSaveMode.files,
      );

      await saver.save(Uint8List.fromList(<int>[1]), 1);
      await saver.save(Uint8List.fromList(<int>[2]), 2);

      expect(File('${temp.path}/1.jpg').readAsBytesSync(), <int>[1]);
      expect(File('${temp.path}/2.jpg').readAsBytesSync(), <int>[2]);
      expect(Directory('${temp.path}/holiday').existsSync(), isFalse);
    });

    test('a second files run does not overwrite the first', () async {
      final SaveLocation location = SaveLocation(folder: temp.path);
      final PageSaver first = await PageSaver.start(
        'holiday.pdf',
        location: location,
        mode: PageSaveMode.files,
      );
      await first.save(Uint8List.fromList(<int>[1]), 1);

      final PageSaver second = await PageSaver.start(
        'holiday.pdf',
        location: location,
        mode: PageSaveMode.files,
      );
      await second.save(Uint8List.fromList(<int>[2]), 1);

      expect(File('${temp.path}/1.jpg').readAsBytesSync(), <int>[1]);
      expect(File('${temp.path}/1 (2).jpg').readAsBytesSync(), <int>[2]);
    });

    test('a second run of the same PDF gives the zip a new name', () async {
      final SaveLocation location = SaveLocation(folder: temp.path);
      for (final int value in <int>[1, 2]) {
        final PageSaver saver = await PageSaver.start(
          'holiday.pdf',
          location: location,
          mode: PageSaveMode.zip,
        );
        await saver.save(Uint8List.fromList(<int>[value]), 1);
        await saver.finish();
      }

      expect(File('${temp.path}/holiday.zip').existsSync(), isTrue);
      expect(File('${temp.path}/holiday (2).zip').existsSync(), isTrue);
    });

    test('a second run of the same PDF gets its own folder', () async {
      final SaveLocation location = SaveLocation(folder: temp.path);

      await PageSaver.start('holiday.pdf', location: location);
      final PageSaver again = await PageSaver.start(
        'holiday.pdf',
        location: location,
      );

      expect(Directory('${temp.path}/holiday (2)').existsSync(), isTrue);
      expect(again.folderLabel, endsWith('holiday (2)'));
    });
  });

  group('PdfSaver in a folder', () {
    late Directory temp;

    setUp(() async {
      temp = await Directory.systemTemp.createTemp('photo2pdf_test');
    });

    tearDown(() async {
      await temp.delete(recursive: true);
    });

    test('writes into the chosen folder without a dialog', () async {
      final Uint8List bytes = Uint8List.fromList(<int>[37, 80, 68, 70]);

      final SaveResult result = await PdfSaver.save(
        bytes,
        'scan.pdf',
        location: SaveLocation(folder: temp.path),
      );

      expect(result.saved, isTrue);
      expect(File('${temp.path}/scan.pdf').readAsBytesSync(), bytes);
      expect(result.displayPath, '${temp.path}/scan.pdf');
    });

    test('does not overwrite an earlier PDF', () async {
      final Uint8List bytes = Uint8List.fromList(<int>[37, 80, 68, 70]);
      final SaveLocation location = SaveLocation(folder: temp.path);

      await PdfSaver.save(bytes, 'scan.pdf', location: location);
      await PdfSaver.save(bytes, 'scan.pdf', location: location);

      expect(File('${temp.path}/scan (2).pdf').existsSync(), isTrue);
    });

    test('creates the folder when it is missing', () async {
      final String nested = '${temp.path}/Photos/PDF';

      await PdfSaver.save(
        Uint8List.fromList(<int>[37, 80, 68, 70]),
        'scan.pdf',
        location: SaveLocation(folder: nested),
      );

      expect(File('$nested/scan.pdf').existsSync(), isTrue);
    });
  });
}
