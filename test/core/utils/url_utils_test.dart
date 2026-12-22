import 'package:flutter_test/flutter_test.dart';
import 'package:meong/core/utils/url_utils.dart';

void main() {
  test('memeriksa URL http(s)', () {
    expect(UrlUtils.isValidHttpUrl('https://catbox.moe/x'), isTrue);
    expect(UrlUtils.isValidHttpUrl('http://example.com/file.jpg'), isTrue);
    expect(UrlUtils.isValidHttpUrl('ftp://example.com/file.jpg'), isFalse);
    expect(UrlUtils.isValidHttpUrl('bukan url'), isFalse);
  });

  test('mengambil nama file dari URL', () {
    expect(
      UrlUtils.fileNameFromUrl('https://files.catbox.moe/abc.jpg?x=1'),
      'abc.jpg',
    );
    expect(UrlUtils.fileNameFromUrl('https://catbox.moe/'), isNull);
  });
}
