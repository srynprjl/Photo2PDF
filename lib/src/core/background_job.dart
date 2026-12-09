/// Runs one CPU-heavy job away from the UI thread.
///
/// A browser has no isolates, so the web build takes a version of this file
/// that runs the job on the page's thread instead.
library;

export 'background_job_io.dart'
    if (dart.library.js_interop) 'background_job_web.dart';
