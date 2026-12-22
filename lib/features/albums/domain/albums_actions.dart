import 'package:meong/core/database/album.dart';
import 'package:meong/core/database/stored_file.dart';

/// Aksi album: buat di catbox lalu simpan lokal, hapus catatan lokal.
abstract interface class AlbumsActions {
  Future<Album> create({
    required String title,
    required String description,
    required List<StoredFile> files,
  });

  Future<void> removeLocal(int id);

  /// Mengambil album publik dari URL lalu menyimpannya ke riwayat lokal.
  Future<Album> importUrl(String url);
}
