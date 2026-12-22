import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:meong/app/app.dart';
import 'package:meong/app/di.dart';
import 'package:meong/core/config/env.dart';
import 'package:meong/core/storage/app_preferences.dart';
import 'package:meong/core/storage/secure_storage.dart';

/// Titik masuk aplikasi; menerima lingkungan dev/prod.
Future<void> bootstrap({required AppEnv env}) async {
  WidgetsFlutterBinding.ensureInitialized();
  final preferences = AppPreferences(SecureStorage());
  final seenOnboarding = await preferences.onboardingSeen();
  runApp(
    ProviderScope(
      overrides: [appEnvProvider.overrideWithValue(env)],
      child: MeongApp(showOnboarding: !seenOnboarding),
    ),
  );
}
