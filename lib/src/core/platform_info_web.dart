import 'dart:typed_data';

/// What the default save folder needs to know about the machine.
class FolderInfo {
  const FolderInfo({
    required this.home,
    required this.separator,
    required this.hasDownloads,
  });

  final String home;
  final String separator;
  final bool hasDownloads;
}

/// The browser has no folders to open: every file goes through the download
/// button of the page.
FolderInfo folderInfo() =>
    const FolderInfo(home: '', separator: '/', hasDownloads: false);

bool get isDesktopOS => false;

bool get isPhoneOS => false;

bool get isWeb => true;

String fileNameFromPath(String path) => path.split('/').last;

/// Dropped files arrive as blob URLs, which this app does not read yet, so the
/// list has nothing to take.
Future<Uint8List?> readFileBytes(String path) async => null;

Future<void> deleteFileQuietly(String path) async {}
