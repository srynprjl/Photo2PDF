/// Where the PDF ended up, or `null` when the user cancelled.
class SaveResult {
  const SaveResult({this.path, this.displayPath});

  /// The real location: a file path on desktop, a content URI on Android, the
  /// downloads folder in a browser.
  final String? path;

  /// A short location a person can understand, e.g. `Downloads/report.pdf`.
  final String? displayPath;

  bool get saved => path != null && path!.isNotEmpty;
}
