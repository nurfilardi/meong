/// Aksi pengaturan: userhash, cadangan JSON, dan tautan.
abstract interface class SettingsActions {
  Future<void> saveUserhash(String value);

  Future<void> clearUserhash();

  /// Mengembalikan true jika file cadangan tersimpan, false jika dibatalkan.
  Future<bool> exportBackup();

  /// Mengembalikan jumlah file yang diimpor, atau null jika dibatalkan.
  Future<int?> importBackup();

  /// Membuka tautan eksternal; false jika gagal.
  Future<bool> openLink(String url);
}
