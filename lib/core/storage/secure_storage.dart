import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:meong/core/config/constants.dart';

/// Penyimpanan aman untuk userhash catbox dan preferensi aplikasi.
class SecureStorage {
  SecureStorage([FlutterSecureStorage? storage])
    : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  Future<String?> readUserhash() => readString(AppConstants.keyUserhash);

  Future<void> writeUserhash(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return clearUserhash();
    return writeString(AppConstants.keyUserhash, trimmed);
  }

  Future<void> clearUserhash() => remove(AppConstants.keyUserhash);

  Future<String?> readCatboxSession() =>
      readString(AppConstants.keyCatboxSession);

  Future<void> writeCatboxSession(String value) =>
      writeString(AppConstants.keyCatboxSession, value);

  Future<void> clearCatboxSession() => remove(AppConstants.keyCatboxSession);

  Future<String?> readString(String key) => _storage.read(key: key);

  Future<void> writeString(String key, String value) {
    return _storage.write(key: key, value: value);
  }

  Future<void> remove(String key) => _storage.delete(key: key);
}
