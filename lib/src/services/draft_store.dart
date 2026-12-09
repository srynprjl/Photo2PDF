/// Keeps the photo list between runs: on disk for a native build, in memory for
/// the browser.
library;

export 'draft_store_io.dart'
    if (dart.library.js_interop) 'draft_store_web.dart';
