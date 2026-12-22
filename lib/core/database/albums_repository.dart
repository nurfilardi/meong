import 'package:meong/core/database/album.dart';

/// Riwayat album lokal.
abstract interface class AlbumsRepository {
  Stream<List<Album>> watchAll();

  Future<Album> add(Album album);

  Future<void> remove(int id);
}
