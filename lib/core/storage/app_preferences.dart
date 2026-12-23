import 'package:meong/core/config/constants.dart';
import 'package:meong/core/storage/secure_storage.dart';

/// Preferensi lokal: sambutan, mute, dan tema.
/// Error secure storage tidak boleh membuat aplikasi crash.
class AppPreferences {
  AppPreferences(this._storage);

  final SecureStorage _storage;

  Future<bool> onboardingSeen() async {
    try {
      return await _storage.readString(AppConstants.keyOnboardingSeen) ==
          'true';
    } catch (_) {
      return false;
    }
  }

  Future<void> setOnboardingSeen(bool value) async {
    try {
      await _storage.writeString(
        AppConstants.keyOnboardingSeen,
        value.toString(),
      );
    } catch (_) {
      // Abaikan.
    }
  }

  Future<String?> languageCode() async {
    try {
      return await _storage.readString(AppConstants.keyLanguage);
    } catch (_) {
      return null;
    }
  }

  Future<void> setLanguageCode(String value) async {
    try {
      await _storage.writeString(AppConstants.keyLanguage, value);
    } catch (_) {
      // Abaikan.
    }
  }

  Future<String> catboxUsername() async {
    try {
      return (await _storage.readString(AppConstants.keyCatboxUsername))
              ?.trim() ??
          '';
    } catch (_) {
      return '';
    }
  }

  Future<void> setCatboxUsername(String value) async {
    try {
      final trimmed = value.trim();
      if (trimmed.isEmpty) {
        await _storage.remove(AppConstants.keyCatboxUsername);
      } else {
        await _storage.writeString(AppConstants.keyCatboxUsername, trimmed);
      }
    } catch (_) {
      // Abaikan; username hanya pelengkap tampilan.
    }
  }

  Future<bool> muted() async {
    try {
      return await _storage.readString(AppConstants.keyMuted) == 'true';
    } catch (_) {
      return false;
    }
  }

  Future<void> setMuted(bool value) async {
    try {
      await _storage.writeString(AppConstants.keyMuted, value.toString());
    } catch (_) {
      // Abaikan.
    }
  }

  Future<String?> themeMode() async {
    try {
      return await _storage.readString(AppConstants.keyThemeMode);
    } catch (_) {
      return null;
    }
  }

  Future<void> setThemeMode(String value) async {
    try {
      await _storage.writeString(AppConstants.keyThemeMode, value);
    } catch (_) {
      // Abaikan.
    }
  }
}
