import 'dart:async';
import 'dart:typed_data';

import '../core/pdf_builder.dart';
import 'pdf_payload.dart';

/// Builds the PDF on the page's own thread.
///
/// A browser has no isolates, so the pages take turns with the screen: after
/// each one the build waits for a timer to fire, which lets the browser paint
/// the progress bar and answer a click. The tab still feels slow on a long
/// document, but it no longer locks up for the whole job, and the panel says so
/// while it runs.
Future<Uint8List> buildPdfInBackground(
  List<Map<String, Object?>> encodedImages,
  Map<String, Object?> encodedOptions,
  void Function(int done, int total) onPage,
) {
  return buildPdf(
    decodeImages(encodedImages),
    decodeOptions(encodedOptions),
    onPage: onPage,
    betweenPages: _letThePagePaint,
  );
}

/// Hands the thread back for one turn, which is long enough for a frame.
Future<void> _letThePagePaint() =>
    Future<void>.delayed(const Duration(milliseconds: 1));
