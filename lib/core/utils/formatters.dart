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

  static String duration(Duration value) {
    final totalSeconds = value.inSeconds < 0 ? 0 : value.inSeconds;
    final hours = totalSeconds ~/ 3600;
    final minutes = (totalSeconds % 3600) ~/ 60;
    final seconds = totalSeconds % 60;
    String two(int number) => number.toString().padLeft(2, '0');
    return hours > 0
        ? '$hours:${two(minutes)}:${two(seconds)}'
        : '$minutes:${two(seconds)}';
  }
}
