/// Fetches the body of the GitHub "latest release" answer.
///
/// Split by platform because a browser has no `HttpClient`, and because a page
/// served from a web server always runs the newest build: there is nothing to
/// update.
library;

export 'release_fetch_io.dart'
    if (dart.library.js_interop) 'release_fetch_web.dart';
