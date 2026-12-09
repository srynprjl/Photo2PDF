import 'dart:typed_data';

import '../core/pdf_builder.dart';
import 'pdf_payload.dart';

/// Builds the PDF on the page's own thread.
///
/// The build is async and yields between pages, so the progress bar still
/// moves; a long document does keep the tab busier than it would on a phone,
/// which is the price of having no isolates in a browser.
Future<Uint8List> buildPdfInBackground(
  List<Map<String, Object?>> encodedImages,
  Map<String, Object?> encodedOptions,
  void Function(int done, int total) onPage,
) {
  return buildPdf(
    decodeImages(encodedImages),
    decodeOptions(encodedOptions),
    onPage: onPage,
  );
}
