/// Konstanta global Meong dan catbox.moe.
abstract final class AppConstants {
  static const String appName = 'Meong';
  static const String packageName = 'id.nurfilardi.meong';
  static const String appVersion = '1.1.0';
  static const String repoUrl = 'https://github.com/nurfilardi/meong';
  static const String donateUrl = 'https://trakteer.id/nurfilardi';
  static const String catboxBaseUrl = 'https://catbox.moe';
  static const String loginUrl = 'https://catbox.moe/user/dologin.php';
  static const String manageAccountUrl = 'https://catbox.moe/user/manage.php';
  static const String resetPasswordUrl = 'https://catbox.moe/user/reset_password.php';
  static const String viewFilesUrl = 'https://catbox.moe/user/view.php';
  static const String registerUrl = 'https://catbox.moe/user/register.php';
  static const String registerActionUrl = 'https://catbox.moe/user/doregister.php';
  static const String telegramUrl = 'https://t.me/filzdev';
  static const String apiUrl = 'https://catbox.moe/user/api.php';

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
  static const String keyOnboardingSeenPrefix = 'settings_onboarding_seen_';
  static const String keyLanguage = 'settings_language';
  static const String keyCatboxUsername = 'catbox_username';
  static const String keyCatboxSession = 'catbox_session';
}
