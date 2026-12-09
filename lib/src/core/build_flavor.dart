/// Which build this is.
///
/// F-Droid (and any other store) owns updates for the copy it ships, so the app
/// must not offer its own: it would send people to a download that fights the
/// store. The release workflow keeps the check; the store build turns it off
/// with `--dart-define=FDROID=true`.
library;

const bool isFdroidBuild = bool.fromEnvironment('FDROID');
