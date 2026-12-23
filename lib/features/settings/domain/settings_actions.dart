/// Aksi pengaturan: membuka tautan eksternal.
abstract interface class SettingsActions {
  /// Membuka tautan eksternal; false jika gagal.
  Future<bool> openLink(String url);
}
