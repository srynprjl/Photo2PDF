import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:photo2pdf/src/core/photo_normalizer.dart';

void main() {
  test('turns a landscape JPEG into a portrait one', () {
    final Uint8List bytes = File(
      'test/fixtures/sample.jpg',
    ).readAsBytesSync();
    final img.Image before = img.decodeImage(bytes)!;

    final Uint8List turned = rotateQuarterTurnBytes(bytes);
    final img.Image after = img.decodeImage(turned)!;

    expect(after.width, before.height);
    expect(after.height, before.width);
    expect(turned.sublist(0, 2), <int>[0xFF, 0xD8], reason: 'still a JPEG');
  });

  test('keeps a PNG a PNG', () {
    final Uint8List bytes = File(
      'test/fixtures/sample.png',
    ).readAsBytesSync();

    final Uint8List turned = rotateQuarterTurnBytes(bytes);

    expect(turned.sublist(0, 4), <int>[0x89, 0x50, 0x4E, 0x47]);
  });

  test('hands back bytes it cannot read', () {
    final Uint8List junk = Uint8List.fromList(<int>[1, 2, 3, 4]);

    expect(rotateQuarterTurnBytes(junk), junk);
  });
}
