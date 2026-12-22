import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:meong/core/config/constants.dart';

/// Penyimpanan aman untuk userhash catbox.
class SecureStorage {
  SecureStorage([FlutterSecureStorage? storage])
    : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  Future<String?> readUserhash() {
    return _storage.read(key: AppConstants.keyUserhash);
  }

  Future<void> writeUserhash(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return clearUserhash();
    return _storage.write(key: AppConstants.keyUserhash, value: trimmed);
  }

  Future<void> clearUserhash() {
    return _storage.delete(key: AppConstants.keyUserhash);
  }
}
