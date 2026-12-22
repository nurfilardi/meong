import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:meong/core/utils/file_validator.dart';

/// Membuang metadata EXIF dan membakar orientasi foto.
abstract final class ExifStripper {
  static const int maxInputBytes = 50 * 1024 * 1024;

  static Uint8List strip(Uint8List bytes, {required String fileName}) {
    if (!FileValidator.isPhoto(fileName)) return bytes;
    try {
      final decoded = img.decodeImage(bytes);
      if (decoded == null) return bytes;
      final oriented = img.bakeOrientation(decoded);
      oriented.exif.clear();
      final extension = FileValidator.extensionOf(fileName);
      final encoded = switch (extension) {
        'jpg' || 'jpeg' => img.encodeJpg(oriented, quality: 92),
        'png' => img.encodePng(oriented),
        'webp' => img.encodeWebP(oriented, quality: 92),
        'bmp' => img.encodeBmp(oriented),
        'tif' || 'tiff' => img.encodeTiff(oriented),
        _ => null,
      };
      if (encoded == null || encoded.isEmpty) return bytes;
      return encoded;
    } catch (_) {
      return bytes;
    }
  }
}
