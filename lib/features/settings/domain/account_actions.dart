/// Aksi akun: userhash dan cadangan JSON.
abstract interface class AccountActions {
  Future<void> saveUserhash(String value);

  Future<void> clearUserhash();

  /// Mengembalikan true jika file cadangan tersimpan, false jika dibatalkan.
  Future<bool> exportBackup();

  /// Mengembalikan jumlah file yang diimpor, atau null jika dibatalkan.
  Future<int?> importBackup();
}
