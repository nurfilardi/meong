import 'package:drift/drift.dart';
import 'package:meong/core/database/album.dart';
import 'package:meong/core/database/albums_repository.dart';
import 'package:meong/core/database/app_database.dart';

/// Implementasi riwayat album dengan drift.
class DriftAlbumsRepository implements AlbumsRepository {
  DriftAlbumsRepository(this._db);

  final AppDatabase _db;

  @override
  Stream<List<Album>> watchAll() {
    final query = _db.select(_db.albums)
      ..orderBy([(row) => OrderingTerm.desc(row.createdAt)]);
    return query.watch().map(
      (rows) => rows.map(_toAlbum).toList(growable: false),
    );
  }

  @override
  Future<Album> add(Album album) async {
    final id = await _db
        .into(_db.albums)
        .insert(
          AlbumsCompanion.insert(
            title: album.title,
            description: Value(album.description),
            url: Value(album.url),
            fileNames: Value(album.fileNames.join(' ')),
            createdAt: album.createdAt,
          ),
        );
    return Album(
      id: id,
      title: album.title,
      description: album.description,
      url: album.url,
      fileNames: album.fileNames,
      createdAt: album.createdAt,
    );
  }

  @override
  Future<void> remove(int id) async {
    await (_db.delete(_db.albums)..where((row) => row.id.equals(id))).go();
  }

  Album _toAlbum(AlbumRow row) {
    final names = row.fileNames
        .split(RegExp(r'\s+'))
        .where((name) => name.isNotEmpty)
        .toList(growable: false);
    return Album(
      id: row.id,
      title: row.title,
      description: row.description,
      url: row.url,
      fileNames: names,
      createdAt: row.createdAt,
    );
  }
}
