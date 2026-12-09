import 'dart:typed_data';

import '../core/pdf_builder.dart';
import '../models/selected_image.dart';

/// Only plain lists, maps and typed data cross an isolate boundary, so both
/// sides rebuild the small objects from those.
List<Map<String, Object?>> encodeImages(List<SelectedImage> images) {
  return <Map<String, Object?>>[
    for (final SelectedImage image in images)
      <String, Object?>{
        'name': image.name,
        'bytes': image.bytes,
        'width': image.width,
        'height': image.height,
      },
  ];
}

Map<String, Object?> encodeOptions(PdfOptions options) {
  return <String, Object?>{
    'pageSize': options.pageSize.name,
    'marginMm': options.marginMm,
    'orientation': options.orientation.name,
    'imageFit': options.imageFit.name,
    'compression': options.compression.name,
    'password': options.password,
  };
}

List<SelectedImage> decodeImages(List<Map<String, Object?>> encoded) {
  final List<SelectedImage> images = <SelectedImage>[];
  for (int i = 0; i < encoded.length; i++) {
    final Map<String, Object?> entry = encoded[i];
    final Object? bytes = entry['bytes'];
    if (bytes is! Uint8List) continue;
    images.add(
      SelectedImage(
        id: i,
        name: entry['name'] as String? ?? 'photo_$i',
        bytes: bytes,
        width: entry['width'] as int? ?? 0,
        height: entry['height'] as int? ?? 0,
      ),
    );
  }
  return images;
}

PdfOptions decodeOptions(Map<String, Object?> encoded) {
  return PdfOptions(
    pageSize: PageSizeMode.values.byName(
      encoded['pageSize'] as String? ?? PageSizeMode.a4.name,
    ),
    marginMm: (encoded['marginMm'] as num?)?.toDouble() ?? 10,
    orientation: PageOrientation.values.byName(
      encoded['orientation'] as String? ?? PageOrientation.auto.name,
    ),
    imageFit: ImageFit.values.byName(
      encoded['imageFit'] as String? ?? ImageFit.fit.name,
    ),
    compression: CompressionLevel.values.byName(
      encoded['compression'] as String? ?? CompressionLevel.original.name,
    ),
    password: encoded['password'] as String?,
  );
}
