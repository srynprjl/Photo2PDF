/// Writes the photos that come out of a PDF.
library;

export 'page_save_mode.dart';
export 'page_saver_io.dart'
    if (dart.library.js_interop) 'page_saver_web.dart';
