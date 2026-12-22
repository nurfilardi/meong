import 'dart:io';

import 'package:meong/core/database/files_repository.dart';
import 'package:meong/core/database/stored_file.dart';
import 'package:meong/core/error/failure.dart';
import 'package:meong/core/network/catbox_client.dart';
import 'package:meong/core/network/catbox_upload_file.dart';
import 'package:meong/core/storage/secure_storage.dart';
import 'package:meong/core/utils/exif_stripper.dart';
import 'package:meong/core/utils/file_validator.dart';
import 'package:meong/core/utils/url_utils.dart';
import 'package:meong/features/share/domain/share_upload_repository.dart';
import 'package:meong/features/share/domain/shared_intent.dart';

/// Implementasi upload dari share Android.
class ShareUploadRepositoryImpl implements ShareUploadRepository {
  ShareUploadRepositoryImpl(this._client, this._files, this._storage);

  final CatboxClient _client;
  final FilesRepository _files;
  final SecureStorage _storage;

  @override
  Future<StoredFile> uploadFile(
    SharedFileInput input, {
    required void Function(double progress) onProgress,
  }) async {
    final file = File(input.path);
    final int size;
    try {
      size = await file.length();
    } catch (_) {
      throw const Failure(FailureCode.fileReadFailed);
    }
    final validation = FileValidator.validate(
      fileName: input.name,
      sizeBytes: size,
    );
    if (validation != null) throw validation;

    final userhash = await _readUserhash();
    final shouldStrip =
        FileValidator.isPhoto(input.name) &&
        size <= ExifStripper.maxInputBytes;

    final CatboxUploadFile upload;
    final int uploadedSize;
    if (shouldStrip) {
      final List<int> stripped;
      try {
        stripped = ExifStripper.strip(
          await file.readAsBytes(),
          fileName: input.name,
        );
      } catch (_) {
        throw const Failure(FailureCode.fileReadFailed);
      }
      final strippedValidation = FileValidator.validate(
        fileName: input.name,
        sizeBytes: stripped.length,
      );
      if (strippedValidation != null) throw strippedValidation;
      uploadedSize = stripped.length;
      upload = CatboxUploadFile(
        name: input.name,
        length: uploadedSize,
        openRead: () => Stream<List<int>>.value(stripped),
      );
    } else {
      uploadedSize = size;
      upload = CatboxUploadFile(
        name: input.name,
        length: uploadedSize,
        openRead: file.openRead,
      );
    }

    final url = await _client.uploadFile(
      file: upload,
      userhash: userhash,
      onProgress: onProgress,
    );
    return _store(
      url: url,
      name: input.name,
      uploadedSize: uploadedSize,
    );
  }

  @override
  Future<StoredFile> uploadUrl(
    String rawUrl, {
    required void Function(double progress) onProgress,
  }) async {
    final sourceUrl = rawUrl.trim();
    if (!UrlUtils.isValidHttpUrl(sourceUrl)) {
      throw const Failure(FailureCode.invalidUrl);
    }
    final userhash = await _readUserhash();
    onProgress(0);
    final url = await _client.uploadUrl(url: sourceUrl, userhash: userhash);
    final fileName =
        UrlUtils.fileNameFromUrl(url) ??
        UrlUtils.fileNameFromUrl(sourceUrl) ??
        'file';
    final name = UrlUtils.fileNameFromUrl(sourceUrl) ?? fileName;
    return _store(url: url, name: name, fileName: fileName, uploadedSize: 0);
  }

  Future<StoredFile> _store({
    required String url,
    required String name,
    required int uploadedSize,
    String? fileName,
  }) async {
    try {
      return await _files.add(
        StoredFile(
          id: 0,
          url: url,
          name: name,
          fileName: fileName ?? UrlUtils.fileNameFromUrl(url) ?? name,
          sizeBytes: uploadedSize,
          category: FileValidator.categoryFor(name),
          createdAt: DateTime.now(),
        ),
      );
    } catch (_) {
      throw const Failure(FailureCode.storage);
    }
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
