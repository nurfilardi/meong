import 'package:meong/core/database/stored_file.dart';
import 'package:meong/features/share/domain/shared_intent.dart';

/// Upload file/URL dari share Android ke catbox.
abstract interface class ShareUploadRepository {
  Future<StoredFile> uploadFile(
    SharedFileInput input, {
    required void Function(double progress) onProgress,
  });

  Future<StoredFile> uploadUrl(
    String url, {
    required void Function(double progress) onProgress,
  });
}
