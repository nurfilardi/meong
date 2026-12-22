/// Informasi paket aplikasi untuk halaman Tentang.
class AppInfo {
  const AppInfo({
    required this.packageName,
    required this.version,
    required this.buildNumber,
  });

  final String packageName;
  final String version;
  final String buildNumber;
}
