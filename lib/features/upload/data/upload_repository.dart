import 'package:file_picker/file_picker.dart';
import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';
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

class _PickedUpload {
  const _PickedUpload({
    required this.name,
    required this.length,
    required this.readBytes,
    required this.openRead,
  });

  factory _PickedUpload.fromPlatformFile(PlatformFile file) {
    return _PickedUpload(
      name: file.name,
      length: () async => file.lengthSync() ?? await file.length() ?? 0,
      readBytes: file.readAsBytes,
      openRead: file.readAsByteStream,
    );
  }

  factory _PickedUpload.fromXFile(XFile file) {
    return _PickedUpload(
      name: file.name,
      length: file.length,
      readBytes: file.readAsBytes,
      openRead: file.openRead,
    );
  }

  final String name;
  final Future<int> Function() length;
  final Future<Uint8List> Function() readBytes;
  final Stream<List<int>> Function() openRead;
}

/// Alur memilih file, upload ke catbox, lalu menyimpan riwayat.
class UploadRepository {
  UploadRepository(this._client, this._files, this._storage);

  final CatboxClient _client;
  final FilesRepository _files;
  final SecureStorage _storage;

  Future<StoredFile?> pickAndUpload(
    UploadSource source, {
    required UploadPickedCallback onPicked,
    required UploadProgressCallback onProgress,
  }) async {
    final _PickedUpload? picked;
    try {
      if (source == UploadSource.gallery) {
        final media = await ImagePicker().pickMedia();
        picked = media == null ? null : _PickedUpload.fromXFile(media);
      } else {
        final file = await FilePicker.pickFile(type: FileType.any);
        picked = file == null ? null : _PickedUpload.fromPlatformFile(file);
      }
    } catch (_) {
      throw const Failure(FailureCode.fileReadFailed);
    }
    if (picked == null) return null;

    final int size;
    try {
      size = await picked.length();
    } catch (_) {
      throw const Failure(FailureCode.fileReadFailed);
    }
    if (size <= 0) throw const Failure(FailureCode.emptyFile);

    final validation = FileValidator.validate(
      fileName: picked.name,
      sizeBytes: size,
    );
    if (validation != null) throw validation;

    onPicked(picked.name);
    final String? userhash;
    try {
      userhash = await _storage.readUserhash();
    } catch (_) {
      throw const Failure(FailureCode.storage);
    }
    final shouldStrip =
        FileValidator.isPhoto(picked.name) &&
        size <= ExifStripper.maxInputBytes;

    final CatboxUploadFile upload;
    final int uploadedSize;
    if (shouldStrip) {
      List<int> stripped;
      try {
        final bytes = await picked.readBytes();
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
        openRead: picked.openRead,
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

    final String? userhash;
    try {
      userhash = await _storage.readUserhash();
    } catch (_) {
      throw const Failure(FailureCode.storage);
    }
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
