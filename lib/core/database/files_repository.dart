import 'package:meong/core/database/stored_file.dart';

/// Riwayat file lokal.
abstract interface class FilesRepository {
  Stream<List<StoredFile>> watchAll();

  Future<StoredFile> add(StoredFile file);

  Future<void> remove(int id);

  Future<String> exportJson();

  Future<int> importJson(String source);
}
