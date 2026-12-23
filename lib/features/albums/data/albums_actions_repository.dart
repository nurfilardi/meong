import 'package:meong/core/database/album.dart';
import 'package:meong/core/database/albums_repository.dart';
import 'package:meong/core/database/stored_file.dart';
import 'package:meong/core/error/failure.dart';
import 'package:meong/core/network/catbox_client.dart';
import 'package:meong/core/storage/secure_storage.dart';
import 'package:meong/features/albums/domain/albums_actions.dart';

/// Implementasi aksi album dengan catbox dan drift.
class AlbumsActionsRepository implements AlbumsActions {
  AlbumsActionsRepository(this._client, this._albums, this._storage);

  final CatboxClient _client;
  final AlbumsRepository _albums;
  final SecureStorage _storage;

  @override
  Future<Album> create({
    required String title,
    required String description,
    required List<StoredFile> files,
  }) async {
    final cleanTitle = title.trim();
    if (cleanTitle.isEmpty || files.isEmpty) {
      throw const Failure(FailureCode.albumFailed);
    }

    final String? userhash;
    try {
      final value = (await _storage.readUserhash())?.trim() ?? '';
      userhash = value.isEmpty ? null : value;
    } catch (_) {
      throw const Failure(FailureCode.storage);
    }
    if (userhash == null) {
      throw const Failure(FailureCode.unauthorized);
    }

    final names = <String>[];
    for (final file in files) {
      if (!names.contains(file.fileName)) names.add(file.fileName);
    }

    final url = await _client.createAlbum(
      userhash: userhash,
      title: cleanTitle,
      description: description.trim(),
      fileNames: names,
    );

    try {
      return await _albums.add(
        Album(
          id: 0,
          title: cleanTitle,
          description: description.trim(),
          url: url,
          fileNames: names,
          createdAt: DateTime.now(),
        ),
      );
    } catch (_) {
      throw const Failure(FailureCode.storage);
    }
  }

  @override
  Future<void> remove(Album album) async {
    final String? userhash;
    try {
      final value = (await _storage.readUserhash())?.trim() ?? '';
      userhash = value.isEmpty ? null : value;
    } catch (_) {
      throw const Failure(FailureCode.storage);
    }
    if (userhash == null) {
      throw const Failure(FailureCode.unauthorized);
    }
    final short = _albumShort(album.url);
    if (short == null) {
      throw const Failure(FailureCode.albumFailed);
    }
    await _client.deleteAlbum(userhash: userhash, short: short);
    try {
      await _albums.remove(album.id);
    } catch (_) {
      throw const Failure(FailureCode.storage);
    }
  }

  String? _albumShort(String? url) {
    if (url == null) return null;
    final uri = Uri.tryParse(url.trim());
    if (uri == null) return null;
    final segments = uri.pathSegments
        .where((segment) => segment.isNotEmpty)
        .toList(growable: false);
    if (segments.length < 2 || segments[segments.length - 2] != 'c') {
      return null;
    }
    final short = segments.last.trim();
    return short.isEmpty ? null : short;
  }
}
