import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:meong/core/database/app_database.dart';
import 'package:meong/core/database/files_repository.dart';
import 'package:meong/core/database/stored_file.dart';
import 'package:meong/core/error/failure.dart';
import 'package:meong/core/utils/file_category.dart';

/// Implementasi riwayat file dengan drift.
class DriftFilesRepository implements FilesRepository {
  DriftFilesRepository(this._db);

  final AppDatabase _db;

  @override
  Stream<List<StoredFile>> watchAll() {
    final query = _db.select(_db.fileRecords)
      ..orderBy([(row) => OrderingTerm.desc(row.createdAt)]);
    return query.watch().map(
      (rows) => rows.map(_toStoredFile).toList(growable: false),
    );
  }

  @override
  Future<StoredFile> add(StoredFile file) async {
    final existing = await _findByUrl(file.url);
    if (existing != null) return _toStoredFile(existing);
    final id = await _insert(file);
    return file.copyWith(id: id);
  }

  @override
  Future<void> remove(int id) async {
    await (_db.delete(_db.fileRecords)..where((row) => row.id.equals(id))).go();
  }

  @override
  Future<String> exportJson() async {
    final rows = await _db.select(_db.fileRecords).get();
    final payload = <String, dynamic>{
      'app': 'meong',
      'version': 1,
      'exportedAt': DateTime.now().toUtc().toIso8601String(),
      'files': rows
          .map(_toStoredFile)
          .map((file) => file.toJson())
          .toList(growable: false),
    };
    return const JsonEncoder.withIndent('  ').convert(payload);
  }

  @override
  Future<int> importJson(String source) async {
    try {
      final decoded = jsonDecode(source);
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('root');
      }
      final rawFiles = decoded['files'];
      if (rawFiles is! List) throw const FormatException('files');

      var imported = 0;
      for (final raw in rawFiles) {
        if (raw is! Map<String, dynamic>) continue;
        final file = StoredFile.fromJson(raw);
        if (await _findByUrl(file.url) != null) continue;
        await _insert(file);
        imported++;
      }
      return imported;
    } on Failure {
      rethrow;
    } on FormatException {
      throw const Failure(FailureCode.invalidBackup);
    } catch (_) {
      throw const Failure(FailureCode.storage);
    }
  }

  Future<FileRecord?> _findByUrl(String url) {
    final query = _db.select(_db.fileRecords)
      ..where((row) => row.url.equals(url));
    return query.getSingleOrNull();
  }

  Future<int> _insert(StoredFile file) {
    return _db
        .into(_db.fileRecords)
        .insert(
          FileRecordsCompanion.insert(
            url: file.url,
            name: file.name,
            fileName: file.fileName,
            sizeBytes: file.sizeBytes,
            mimeType: Value(file.mimeType),
            category: file.category.name,
            createdAt: file.createdAt,
          ),
        );
  }

  StoredFile _toStoredFile(FileRecord row) {
    return StoredFile(
      id: row.id,
      url: row.url,
      name: row.name,
      fileName: row.fileName,
      sizeBytes: row.sizeBytes,
      mimeType: row.mimeType,
      category: _categoryFrom(row.category),
      createdAt: row.createdAt,
    );
  }

  FileCategory _categoryFrom(String value) {
    for (final category in FileCategory.values) {
      if (category.name == value) return category;
    }
    return FileCategory.other;
  }
}
