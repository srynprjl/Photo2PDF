import 'dart:io';
import 'dart:typed_data';

import 'package:desktop_drop/desktop_drop.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:photo2pdf/src/services/image_picker_service.dart';

Uint8List _fixture(String name) =>
    File('test/fixtures/$name').readAsBytesSync();

void main() {
  // A desktop drop arrives as a path and a browser drop as bytes, so both kinds
  // of DropItem are checked here without a window.
  group('ImagePickerService.addDropped', () {
    late Directory temp;

    setUp(() => temp = Directory.systemTemp.createTempSync('drop_test'));
    tearDown(() => temp.deleteSync(recursive: true));

    String write(String name, List<int> bytes) {
      final File file = File('${temp.path}/$name')
        ..writeAsBytesSync(bytes, flush: true);
      return file.path;
    }

    test('reads dropped photos', () async {
      final PickedImages picked = await ImagePickerService.instance.addDropped(
        <DropItem>[
          DropItemFile(write('one.jpg', _fixture('sample.jpg'))),
          DropItemFile(write('two.png', _fixture('sample.png'))),
        ],
      );

      expect(picked.rejected, isEmpty);
      expect(picked.images, hasLength(2));
      expect(picked.images.first.name, 'one.jpg');
      expect(picked.images.first.width, 800);
      expect(picked.images.first.height, 600);
      expect(picked.images[1].name, 'two.png');
      expect(picked.images[1].isJpeg, isFalse);
    });

    test('reads a drop that carries its bytes instead of a path', () async {
      final PickedImages picked = await ImagePickerService.instance.addDropped(
        <DropItem>[
          DropItemFile.fromData(_fixture('sample.jpg'), name: 'dropped.jpg'),
        ],
      );

      expect(picked.rejected, isEmpty);
      expect(picked.images.single.width, 800);
      // A path-less item has no name of its own off the web; the browser does
      // pass the real file name.
      expect(picked.images.single.name, anyOf(isEmpty, 'dropped.jpg'));
    });

    test('names the files it could not use', () async {
      final PickedImages picked = await ImagePickerService.instance.addDropped(
        <DropItem>[
          DropItemFile(write('notes.txt', <int>[1, 2, 3, 4])),
          DropItemFile('${temp.path}/missing.jpg'),
          DropItemFile(write('good.jpg', _fixture('sample.jpg'))),
        ],
      );

      expect(picked.images, hasLength(1));
      expect(picked.images.single.name, 'good.jpg');
      expect(picked.rejected, <String>['notes.txt', 'missing.jpg']);
    });

    test('handles nothing being dropped', () async {
      final PickedImages picked = await ImagePickerService.instance
          .addDropped(const <DropItem>[]);

      expect(picked.images, isEmpty);
      expect(picked.rejected, isEmpty);
    });
  });
}
