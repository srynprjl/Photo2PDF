import 'dart:isolate';
import 'dart:typed_data';

import '../core/pdf_builder.dart';
import 'pdf_payload.dart';

/// Builds the PDF on a background isolate and reports each finished page.
Future<Uint8List> buildPdfInBackground(
  List<Map<String, Object?>> encodedImages,
  Map<String, Object?> encodedOptions,
  void Function(int done, int total) onPage,
) {
  final ReceivePort reports = ReceivePort();
  final SendPort send = reports.sendPort;
  reports.listen((Object? event) {
    if (event is List<Object?> && event.length == 2) {
      final Object? done = event[0];
      final Object? of = event[1];
      if (done is int && of is int) {
        onPage(done, of);
      }
    }
  });

  return _buildOnIsolate(encodedImages, encodedOptions, send).whenComplete(
    reports.close,
  );
}

/// Hands the job to `Isolate.run`.
///
/// The closure is made here, at the top level, rather than in the caller on
/// purpose: a closure carries the whole context of the function that made it,
/// and that context holds the caller's progress callback — which reaches back
/// into a screen and makes the message unsendable.
Future<Uint8List> _buildOnIsolate(
  List<Map<String, Object?>> encodedImages,
  Map<String, Object?> encodedOptions,
  SendPort send,
) {
  return Isolate.run(
    () => buildPdf(
      decodeImages(encodedImages),
      decodeOptions(encodedOptions),
      onPage: (int done, int total) => send.send(<Object?>[done, total]),
    ),
  );
}
