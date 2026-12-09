import 'dart:convert';
import 'dart:io';

/// The JSON body of `releases/latest`, or `null` for any failure.
Future<String?> fetchLatestReleaseBody(Uri latest) async {
  final HttpClient client = HttpClient()
    ..connectionTimeout = const Duration(seconds: 6);
  try {
    final HttpClientRequest request = await client.getUrl(latest);
    request.headers.set(HttpHeaders.userAgentHeader, 'Photo2PDF');
    request.headers.set(
      HttpHeaders.acceptHeader,
      'application/vnd.github+json',
    );
    final HttpClientResponse response = await request.close();
    if (response.statusCode != HttpStatus.ok) {
      return null;
    }
    return await response.transform(utf8.decoder).join();
  } finally {
    client.close(force: true);
  }
}
