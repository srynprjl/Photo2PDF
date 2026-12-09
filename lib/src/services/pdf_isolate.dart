/// Builds the PDF off the UI thread.
///
/// A browser has no isolates to send a progress port through, so the web build
/// takes a version of this file that builds on the page's own thread.
library;

export 'pdf_isolate_io.dart'
    if (dart.library.js_interop) 'pdf_isolate_web.dart';
