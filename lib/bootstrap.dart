import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker_android/image_picker_android.dart';
import 'package:image_picker_platform_interface/image_picker_platform_interface.dart';
import 'package:material_ui/material_ui.dart';
import 'package:meong/app/app.dart';
import 'package:meong/app/di.dart';
import 'package:meong/app/theme_mode_codec.dart';
import 'package:meong/core/audio/sfx_player.dart';
import 'package:meong/core/config/env.dart';
import 'package:meong/core/storage/app_preferences.dart';
import 'package:meong/core/storage/secure_storage.dart';

/// Titik masuk aplikasi; menerima lingkungan dev/prod.
Future<void> bootstrap({required AppEnv env}) async {
  WidgetsFlutterBinding.ensureInitialized();
  final picker = ImagePickerPlatform.instance;
  if (picker is ImagePickerAndroid) picker.useAndroidPhotoPicker = true;
  final preferences = AppPreferences(SecureStorage());
  final seenOnboarding = await preferences.onboardingSeen();
  final languageCode = await preferences.languageCode();
  final locale = languageCode == 'en' || languageCode == 'id'
      ? Locale(languageCode!)
      : null;
  final muted = await preferences.muted();
  final themeMode = themeModeFromString(await preferences.themeMode());

  runApp(
    ProviderScope(
      overrides: [
        appEnvProvider.overrideWithValue(env),
        appPreferencesProvider.overrideWithValue(preferences),
        sfxPlayerProvider.overrideWithValue(SfxPlayer(muted)),
        themeModeProvider.overrideWith(() => ThemeModeNotifier(themeMode)),
        localeProvider.overrideWith(() => LocaleNotifier(locale)),
      ],
      child: MeongApp(
        showOnboarding: !seenOnboarding,
        listenForShares: true,
        showSplash: true,
        requireLogin: true,
      ),
    ),
  );
}
