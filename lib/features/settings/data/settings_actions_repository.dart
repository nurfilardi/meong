import 'dart:convert';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:meong/core/database/files_repository.dart';
import 'package:meong/core/error/failure.dart';
import 'package:meong/core/storage/secure_storage.dart';
import 'package:meong/features/settings/domain/settings_actions.dart';
import 'package:url_launcher/url_launcher.dart';

/// Implementasi aksi pengaturan dengan storage, file picker, JSON, dan tautan.
class SettingsActionsRepository implements SettingsActions {
  SettingsActionsRepository(this._storage, this._files);

  final SecureStorage _storage;
  final FilesRepository _files;

  @override
  Future<void> saveUserhash(String value) async {
    try {
      await _storage.writeUserhash(value);
    } catch (_) {
      throw const Failure(FailureCode.storage);
    }
  }

  @override
  Future<void> clearUserhash() async {
    try {
      await _storage.clearUserhash();
    } catch (_) {
      throw const Failure(FailureCode.storage);
    }
  }

  @override
  Future<bool> exportBackup() async {
    try {
      final source = await _files.exportJson();
      final bytes = Uint8List.fromList(utf8.encode(source));
      final uri = await FilePicker.saveFile(
        fileName: 'meong-backup.json',
        bytes: bytes,
        mimeType: 'application/json',
      );
      return uri != null;
    } on Failure {
      rethrow;
    } catch (_) {
      throw const Failure(FailureCode.storage);
    }
  }

  @override
  Future<int?> importBackup() async {
    try {
      final picked = await FilePicker.pickFile(type: FileType.any);
      if (picked == null) return null;
      final bytes = await picked.readAsBytes();
      final source = utf8.decode(bytes);
      return await _files.importJson(source);
    } on Failure {
      rethrow;
    } on FormatException {
      throw const Failure(FailureCode.invalidBackup);
    } catch (_) {
      throw const Failure(FailureCode.storage);
    }
  }

  @override
  Future<bool> openLink(String url) async {
    try {
      final uri = Uri.tryParse(url);
      if (uri == null) return false;
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }
}
