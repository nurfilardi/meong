import 'package:meong/core/database/album.dart';
import 'package:meong/core/database/stored_file.dart';

/// Aksi album: buat di catbox lalu simpan lokal, hapus remote + lokal.
abstract interface class AlbumsActions {
  Future<Album> create({
    required String title,
    required String description,
    required List<StoredFile> files,
  });

  Future<void> remove(Album album);
}
