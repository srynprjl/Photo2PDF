/// Writes the finished PDF: to a folder on a native build, to the browser's
/// downloads on the web.
library;

export 'save_result.dart';
export 'pdf_saver_io.dart'
    if (dart.library.js_interop) 'pdf_saver_web.dart';
