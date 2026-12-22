import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:meong/core/utils/formatters.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('en');
  });

  test('memformat ukuran byte', () {
    expect(Formatters.bytes(0, locale: 'en'), '0 B');
    expect(Formatters.bytes(1536, locale: 'en'), '1.5 KB');
    expect(Formatters.bytes(860 * 1024, locale: 'en'), '860 KB');
    expect(Formatters.bytes(2 * 1024 * 1024, locale: 'en'), '2 MB');
  });

  test('memformat tanggal', () {
    expect(
      Formatters.date(DateTime(2026, 12, 22), locale: 'en'),
      'Dec 22, 2026',
    );
  });
}
