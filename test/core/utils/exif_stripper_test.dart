import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:meong/core/utils/exif_stripper.dart';

void main() {
  test('membuang EXIF dan membakar orientasi', () {
    final source = img.Image(width: 8, height: 4);
    img.fill(source, color: img.ColorRgb8(200, 100, 50));
    source.exif.imageIfd.orientation = 6;
    final jpeg = img.encodeJpg(source);

    final result = ExifStripper.strip(jpeg, fileName: 'foto.jpg');
    final decoded = img.decodeJpg(result);

    expect(decoded, isNotNull);
    expect(decoded!.width, 4);
    expect(decoded.height, 8);
    expect(decoded.exif.imageIfd.hasOrientation, isFalse);
    expect(decoded.exif.isEmpty, isTrue);
  });

  test('file non-foto tidak diubah', () {
    final bytes = Uint8List.fromList(<int>[1, 2, 3]);
    expect(ExifStripper.strip(bytes, fileName: 'data.bin'), same(bytes));
  });
}
