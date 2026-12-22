import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:meong/core/audio/sfx_player.dart';
import 'package:meong/core/config/env.dart';
import 'package:meong/core/database/app_database.dart';
import 'package:meong/core/database/drift_files_repository.dart';
import 'package:meong/core/database/files_repository.dart';
import 'package:meong/core/network/catbox_client.dart';
import 'package:meong/core/network/dio_provider.dart';
import 'package:meong/core/storage/app_preferences.dart';
import 'package:meong/core/storage/secure_storage.dart';
import 'package:meong/features/files/data/files_actions_repository.dart';
import 'package:meong/features/files/domain/files_actions.dart';
import 'package:meong/features/upload/data/upload_repository.dart';

/// Lingkungan aktif; di-override di bootstrap.
final appEnvProvider = Provider<AppEnv>((ref) => AppEnv.prod);

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final database = AppDatabase();
  ref.onDispose(() {
    database.close();
  });
  return database;
});

final filesRepositoryProvider = Provider<FilesRepository>((ref) {
  return DriftFilesRepository(ref.watch(appDatabaseProvider));
});

final secureStorageProvider = Provider<SecureStorage>((ref) {
  return SecureStorage();
});

final appPreferencesProvider = Provider<AppPreferences>((ref) {
  return AppPreferences(ref.watch(secureStorageProvider));
});

final sfxPlayerProvider = Provider<SfxPlayer>((ref) {
  final player = SfxPlayer();
  ref.onDispose(player.dispose);
  return player;
});

final catboxClientProvider = Provider<CatboxClient>((ref) {
  return CatboxClient(ref.watch(dioProvider));
});

final uploadRepositoryProvider = Provider<UploadRepository>((ref) {
  return UploadRepository(
    ref.watch(catboxClientProvider),
    ref.watch(filesRepositoryProvider),
    ref.watch(secureStorageProvider),
  );
});

final filesActionsProvider = Provider<FilesActions>((ref) {
  return FilesActionsRepository(
    ref.watch(catboxClientProvider),
    ref.watch(filesRepositoryProvider),
    ref.watch(secureStorageProvider),
  );
});

/// Mode tema aplikasi (system/light/dark).
final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(
  ThemeModeNotifier.new,
);

class ThemeModeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() => ThemeMode.system;

  void setMode(ThemeMode mode) {
    state = mode;
  }
}
