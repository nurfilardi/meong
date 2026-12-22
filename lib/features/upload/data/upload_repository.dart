import 'package:file_picker/file_picker.dart';
import 'package:meong/core/database/files_repository.dart';
import 'package:meong/core/database/stored_file.dart';
import 'package:meong/core/error/failure.dart';
import 'package:meong/core/network/catbox_client.dart';
import 'package:meong/core/network/catbox_upload_file.dart';
import 'package:meong/core/storage/secure_storage.dart';
import 'package:meong/core/utils/exif_stripper.dart';
import 'package:meong/core/utils/file_validator.dart';
import 'package:meong/core/utils/url_utils.dart';
import 'package:meong/features/upload/domain/upload_source.dart';

typedef UploadProgressCallback = void Function(double progress);
typedef UploadPickedCallback = void Function(String fileName);

/// Alur memilih file, upload ke catbox, lalu menyimpan riwayat.
class UploadRepository {
  UploadRepository({
    required CatboxClient client,
    required FilesRepository files,
    required SecureStorage storage,
  }) : _client = client,
       _files = files,
       _storage = storage;

  final CatboxClient _client;
  final FilesRepository _files;
  final SecureStorage _storage;

  Future<StoredFile?> pickAndUpload(
    UploadSource source, {
    required UploadPickedCallback onPicked,
    required UploadProgressCallback onProgress,
  }) async {
    PlatformFile? picked;
    try {
      picked = await FilePicker.pickFile(
        type: source == UploadSource.gallery ? FileType.image : FileType.any,
      );
    } catch (_) {
      throw const Failure(FailureCode.fileReadFailed);
    }
    if (picked == null) return null;

    int? size;
    try {
      size = picked.lengthSync() ?? await picked.length();
    } catch (_) {
      throw const Failure(FailureCode.fileReadFailed);
    }
    if (size == null) throw const Failure(FailureCode.fileReadFailed);

    final validation = FileValidator.validate(
      fileName: picked.name,
      sizeBytes: size,
    );
    if (validation != null) throw validation;

    onPicked(picked.name);
    final userhash = await _storage.readUserhash();
    final shouldStrip =
        FileValidator.isPhoto(picked.name) &&
        size <= ExifStripper.maxInputBytes;

    final CatboxUploadFile upload;
    final int uploadedSize;
    if (shouldStrip) {
      List<int> stripped;
      try {
        final bytes = await picked.readAsBytes();
        stripped = ExifStripper.strip(bytes, fileName: picked.name);
      } catch (_) {
        throw const Failure(FailureCode.fileReadFailed);
      }
      final strippedValidation = FileValidator.validate(
        fileName: picked.name,
        sizeBytes: stripped.length,
      );
      if (strippedValidation != null) throw strippedValidation;
      uploadedSize = stripped.length;
      upload = CatboxUploadFile(
        name: picked.name,
        length: uploadedSize,
        openRead: () => Stream<List<int>>.value(stripped),
      );
    } else {
      uploadedSize = size;
      upload = CatboxUploadFile(
        name: picked.name,
        length: uploadedSize,
        openRead: () => picked!.readAsByteStream(),
      );
    }

    final url = await _client.uploadFile(
      file: upload,
      userhash: userhash,
      onProgress: onProgress,
    );

    return _files.add(
      StoredFile(
        id: 0,
        url: url,
        name: picked.name,
        fileName: UrlUtils.fileNameFromUrl(url) ?? picked.name,
        sizeBytes: uploadedSize,
        category: FileValidator.categoryFor(picked.name),
        createdAt: DateTime.now(),
      ),
    );
  }

  Future<StoredFile> uploadFromUrl(
    String rawUrl, {
    required UploadProgressCallback onProgress,
  }) async {
    final sourceUrl = rawUrl.trim();
    if (!UrlUtils.isValidHttpUrl(sourceUrl)) {
      throw const Failure(FailureCode.invalidUrl);
    }

    final userhash = await _storage.readUserhash();
    onProgress(0);
    final url = await _client.uploadUrl(url: sourceUrl, userhash: userhash);
    final fileName =
        UrlUtils.fileNameFromUrl(url) ??
        UrlUtils.fileNameFromUrl(sourceUrl) ??
        'file';
    final name = UrlUtils.fileNameFromUrl(sourceUrl) ?? fileName;

    return _files.add(
      StoredFile(
        id: 0,
        url: url,
        name: name,
        fileName: fileName,
        sizeBytes: 0,
        category: FileValidator.categoryFor(name),
        createdAt: DateTime.now(),
      ),
    );
  }
}
