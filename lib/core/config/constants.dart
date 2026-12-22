/// Konstanta global Meong dan catbox.moe.
abstract final class AppConstants {
  static const String appName = 'Meong';
  static const String apiUrl = 'https://catbox.moe/user/api.php';
  static const String filesBaseUrl = 'https://files.catbox.moe';

  /// Batas ukuran upload: 200 MB.
  static const int maxUploadBytes = 200 * 1024 * 1024;

  /// Ekstensi yang selalu ditolak.
  static const Set<String> blockedExtensions = <String>{
    'exe',
    'scr',
    'cpl',
    'jar',
  };

  /// Awalan ekstensi yang ditolak (mis. .doc, .docx, .docm).
  static const Set<String> blockedExtensionPrefixes = <String>{'doc'};

  /// Kunci secure storage.
  static const String keyUserhash = 'catbox_userhash';
  static const String keyThemeMode = 'settings_theme_mode';
  static const String keyMuted = 'settings_muted';
  static const String keyOnboardingSeen = 'settings_onboarding_seen';
  static const String keyUserName = 'settings_user_name';
}
