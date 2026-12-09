import 'dart:convert';

import 'package:package_info_plus/package_info_plus.dart';

import 'release_fetch.dart';

/// A newer release than the one running, as published on GitHub.
class AppRelease {
  const AppRelease({
    required this.version,
    required this.currentVersion,
    required this.url,
  });

  /// Tag without its `v`, e.g. `1.0.2`.
  final String version;

  /// What this build says it is, for the line under the title.
  final String currentVersion;

  /// The release page, opened in the browser.
  final String url;
}

/// Asks GitHub whether a newer release exists.
///
/// Silent by design: no network, a rate limit, a repository with no releases
/// yet and a malformed answer all mean "no banner", never an error the user has
/// to read.
class UpdateCheck {
  UpdateCheck._();

  static final UpdateCheck instance = UpdateCheck._();

  /// The repository whose `releases/latest` is compared against.
  static const String repo = 'srynprjl/Photo2PDF';

  static final Uri _latest = Uri.parse(
    'https://api.github.com/repos/$repo/releases/latest',
  );

  Future<AppRelease?> check() async {
    try {
      final String current = (await PackageInfo.fromPlatform()).version;
      final String? body = await fetchLatestReleaseBody(_latest);
      if (body == null) {
        return null;
      }

      final Object? decoded = jsonDecode(body);
      if (decoded is! Map<String, dynamic>) {
        return null;
      }
      final Object? tag = decoded['tag_name'];
      final Object? url = decoded['html_url'];
      if (tag is! String || url is! String) {
        return null;
      }

      final String version = tag.startsWith('v') ? tag.substring(1) : tag;
      if (!isNewerVersion(version, current)) {
        return null;
      }
      return AppRelease(version: version, currentVersion: current, url: url);
    } catch (_) {
      // Offline, rate limited, no releases, no platform implementation: all of
      // it means "no banner", and none of it may reach the user as an error.
      return null;
    }
  }
}

/// Whether [candidate] is a later release than [current].
///
/// Only the numeric part is compared, so `v1.0.2`, `1.0.2` and `1.0.2+3` are
/// the same release, and a pre-release suffix (`1.1.0-beta.1`) counts as its
/// numbers rather than being thrown away.
bool isNewerVersion(String candidate, String current) {
  List<int> parts(String version) {
    final String numbers = version.replaceFirst(RegExp(r'^v'), '');
    return <int>[
      for (final String piece in numbers.split('.'))
        int.tryParse(RegExp(r'^\d+').stringMatch(piece) ?? '') ?? 0,
    ];
  }

  final List<int> next = parts(candidate);
  final List<int> now = parts(current);
  for (int i = 0; i < 3; i++) {
    final int a = i < next.length ? next[i] : 0;
    final int b = i < now.length ? now[i] : 0;
    if (a != b) {
      return a > b;
    }
  }
  return false;
}
