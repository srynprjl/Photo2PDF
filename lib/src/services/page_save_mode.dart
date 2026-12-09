/// How the photos of a PDF are handed over.
enum PageSaveMode {
  /// One zip holding every numbered photo: `holiday/1.jpg`, `2.jpg` and so on.
  zip,

  /// A folder named after the PDF, holding `1.jpg`, `2.jpg` and so on.
  ///
  /// A browser cannot make a folder, so the web build does not offer this one.
  folder,

  /// One file per page, side by side in the save folder or the download list.
  files,
}

/// What a given platform starts with: a folder on a computer or a phone, one
/// zip in a browser.
PageSaveMode defaultPageSaveMode({required bool web}) =>
    web ? PageSaveMode.zip : PageSaveMode.folder;
