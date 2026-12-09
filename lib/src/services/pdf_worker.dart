import 'dart:typed_data';

import '../core/pdf_builder.dart';
import '../models/selected_image.dart';
import 'pdf_isolate.dart';
import 'pdf_payload.dart';

/// How far the PDF has got.
class PdfProgress {
  const PdfProgress({required this.done, required this.total});

  final int done;
  final int total;

  /// Every page is in; what is left is writing the file.
  bool get lastPageDone => done >= total;

  String get label =>
      lastPageDone ? 'Writing the file…' : 'Page $done of $total';

  /// 0..1 for a progress bar; `null` when there is nothing to divide by.
  double? get fraction =>
      total <= 0 ? null : (done / total).clamp(0.0, 1.0).toDouble();
}

/// Builds the PDF away from the UI thread.
///
/// Encoding a few dozen photos takes seconds, and doing it on the UI isolate
/// freezes the app for exactly that long. Everything the builder needs is plain
/// data, so the work moves across and the page count comes back as it goes.
class PdfWorker {
  PdfWorker._();

  static Future<Uint8List> build(
    List<SelectedImage> images,
    PdfOptions options, {
    void Function(PdfProgress progress)? onProgress,
  }) async {
    if (images.isEmpty) {
      throw ArgumentError.value(images, 'images', 'cannot be empty');
    }

    onProgress?.call(PdfProgress(done: 0, total: images.length));

    return buildPdfInBackground(
      encodeImages(images),
      encodeOptions(options),
      (int done, int total) => onProgress?.call(
        PdfProgress(done: done, total: total),
      ),
    );
  }
}
