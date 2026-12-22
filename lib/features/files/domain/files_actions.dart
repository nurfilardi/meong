import 'package:meong/core/database/stored_file.dart';
import 'package:meong/features/files/domain/delete_outcome.dart';

/// Aksi yang tersedia untuk satu file di riwayat.
abstract interface class FilesActions {
  Future<bool> canDeleteRemote();

  Future<DeleteOutcome> delete(StoredFile file);
}
