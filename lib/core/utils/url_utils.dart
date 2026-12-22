/// Pemeriksaan dan pengambilan nama file dari URL.
abstract final class UrlUtils {
  static bool isValidHttpUrl(String value) {
    final uri = Uri.tryParse(value.trim());
    return uri != null &&
        (uri.scheme == 'http' || uri.scheme == 'https') &&
        uri.host.isNotEmpty;
  }

  static bool isHttpsUrl(String value) {
    final uri = Uri.tryParse(value.trim());
    return uri != null && uri.scheme == 'https' && uri.host.isNotEmpty;
  }

  static String? fileNameFromUrl(String value) {
    final uri = Uri.tryParse(value.trim());
    if (uri == null) return null;
    for (final segment in uri.pathSegments.reversed) {
      final name = segment.trim();
      if (name.isNotEmpty) return name;
    }
    return null;
  }
}
