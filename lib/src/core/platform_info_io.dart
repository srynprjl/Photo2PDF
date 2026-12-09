import 'dart:io';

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

FolderInfo folderInfo() {
  final Map<String, String> env = Platform.environment;
  final String home =
      env['HOME'] ?? env['USERPROFILE'] ?? Directory.current.path;
  final String separator = Platform.pathSeparator;
  return FolderInfo(
    home: home,
    separator: separator,
    hasDownloads: Directory('$home${separator}Downloads').existsSync(),
  );
}

bool get isDesktopOS =>
    Platform.isLinux || Platform.isWindows || Platform.isMacOS;

bool get isPhoneOS => Platform.isAndroid || Platform.isIOS;

bool get isWeb => false;

Future<void> deleteFileQuietly(String path) async {
  try {
    await File(path).delete();
  } on FileSystemException {
    // The system clears its own cache; a leftover file is harmless.
  }
}
