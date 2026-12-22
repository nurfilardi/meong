import 'package:meong/core/database/files_repository.dart';
import 'package:meong/core/database/stored_file.dart';
import 'package:meong/core/error/failure.dart';
import 'package:meong/core/network/catbox_client.dart';
import 'package:meong/core/network/file_downloader.dart';
import 'package:meong/core/storage/secure_storage.dart';
import 'package:meong/features/files/domain/delete_outcome.dart';
import 'package:meong/features/files/domain/files_actions.dart';

/// Hapus file dari catbox (jika punya userhash) lalu dari riwayat lokal.
class FilesActionsRepository implements FilesActions {
  FilesActionsRepository(
    this._client,
    this._files,
    this._storage,
    this._downloader,
  );

  final CatboxClient _client;
  final FilesRepository _files;
  final SecureStorage _storage;
  final FileDownloader _downloader;

  @override
  Future<bool> canDeleteRemote() async {
    return await _readUserhash() != null;
  }

  @override
  Future<DeleteOutcome> delete(StoredFile file) async {
    final userhash = await _readUserhash();
    if (userhash != null) {
      await _client.deleteFiles(
        userhash: userhash,
        fileNames: <String>[file.fileName],
      );
    }

    try {
      await _files.remove(file.id);
    } catch (_) {
      throw const Failure(FailureCode.storage);
    }
    return userhash != null
        ? DeleteOutcome.remoteAndLocal
        : DeleteOutcome.localOnly;
  }

  @override
  Future<bool> download(StoredFile file) {
    final name = file.extension == null ? file.fileName : file.name;
    return _downloader.download(
      url: file.url,
      fileName: name,
      mimeType: file.mimeType,
    );
  }

  Future<String?> _readUserhash() async {
    try {
      final value = (await _storage.readUserhash())?.trim() ?? '';
      return value.isEmpty ? null : value;
    } catch (_) {
      throw const Failure(FailureCode.storage);
    }
  }
}
