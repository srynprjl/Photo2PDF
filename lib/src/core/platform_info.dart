/// The few things that differ between the native builds and the browser.
///
/// Everything here is behind a conditional import: a build for the web takes
/// the browser version, which never touches `dart:io`.
library;

export 'platform_info_io.dart'
    if (dart.library.js_interop) 'platform_info_web.dart';
