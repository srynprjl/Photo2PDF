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

Future<void> deleteFileQuietly(String path) async {}
