/// Hasil penghapusan file.
enum DeleteOutcome {
  /// File dihapus dari catbox.moe dan riwayat lokal.
  remoteAndLocal,

  /// Userhash belum diatur; hanya riwayat lokal yang dihapus.
  localOnly,
}
