import 'package:flutter_test/flutter_test.dart';
import 'package:photo2pdf/src/services/update_check.dart';

void main() {
  group('isNewerVersion', () {
    test('sees a later patch', () {
      expect(isNewerVersion('1.0.2', '1.0.1'), isTrue);
    });

    test('ignores the same release', () {
      expect(isNewerVersion('1.0.1', '1.0.1'), isFalse);
    });

    test('maximum is not newer than itself', () {
      expect(isNewerVersion('2.0.0', '10.0.0'), isFalse);
    });

    test('compares each number, not the strings', () {
      expect(isNewerVersion('1.0.10', '1.0.9'), isTrue);
      expect(isNewerVersion('1.9.0', '1.10.0'), isFalse);
    });

    test('accepts a tag with a v and a build number', () {
      expect(isNewerVersion('v1.1.0', '1.0.9+4'), isTrue);
      expect(isNewerVersion('1.0.0', '1.0.0+7'), isFalse);
    });

    test('a pre-release counts as its own version numbers', () {
      expect(isNewerVersion('1.1.0', '1.1.0-beta.1'), isFalse);
      expect(isNewerVersion('1.1.0-beta.1', '1.0.0'), isTrue);
    });
  });
}
