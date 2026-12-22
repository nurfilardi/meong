import 'package:intl/intl.dart';

/// Format ukuran dan tanggal untuk tampilan.
abstract final class Formatters {
  static String bytes(int bytes, {String locale = 'id'}) {
    if (bytes <= 0) return '0 B';
    const units = <String>['B', 'KB', 'MB', 'GB', 'TB'];
    var value = bytes.toDouble();
    var index = 0;
    while (value >= 1024 && index < units.length - 1) {
      value /= 1024;
      index++;
    }
    final pattern = index == 0 ? '#,##0' : '#,##0.#';
    return '${NumberFormat(pattern, locale).format(value)} ${units[index]}';
  }

  static String date(DateTime value, {String locale = 'id'}) {
    return DateFormat.yMMMd(locale).format(value.toLocal());
  }
}
