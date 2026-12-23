import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:meong/app/theme_mode_codec.dart';
import 'package:meong/core/audio/sfx_player.dart';
import 'package:meong/core/auth/auth_repository.dart';
import 'package:meong/core/auth/auth_session.dart';
import 'package:meong/core/config/app_info.dart';
import 'package:meong/core/config/constants.dart';
import 'package:meong/core/config/env.dart';
import 'package:meong/core/database/stored_file.dart';
import 'package:meong/core/error/failure.dart';
import 'package:meong/core/database/albums_repository.dart';
import 'package:meong/core/database/app_database.dart';
import 'package:meong/core/database/drift_albums_repository.dart';
import 'package:meong/core/database/drift_files_repository.dart';
import 'package:meong/core/database/files_repository.dart';
import 'package:meong/core/network/catbox_auth_client.dart';
import 'package:meong/core/network/catbox_client.dart';
import 'package:meong/core/network/dio_provider.dart';
import 'package:meong/core/network/file_downloader.dart';
import 'package:meong/core/storage/app_preferences.dart';
import 'package:meong/core/storage/secure_storage.dart';
import 'package:meong/features/albums/data/albums_actions_repository.dart';
import 'package:meong/features/albums/domain/albums_actions.dart';
import 'package:meong/features/files/data/files_actions_repository.dart';
import 'package:meong/features/files/domain/files_actions.dart';
import 'package:meong/features/settings/data/settings_actions_repository.dart';
import 'package:meong/features/settings/domain/settings_actions.dart';
import 'package:meong/features/share/data/share_upload_repository_impl.dart';
import 'package:meong/features/share/domain/share_upload_repository.dart';
import 'package:meong/features/upload/data/upload_repository.dart';
import 'package:package_info_plus/package_info_plus.dart';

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

final albumsRepositoryProvider = Provider<AlbumsRepository>((ref) {
  final owner = ref.watch(authSessionProvider).value?.username ?? '';
  return DriftAlbumsRepository(ref.watch(appDatabaseProvider), owner);
});

final secureStorageProvider = Provider<SecureStorage>((ref) {
  return SecureStorage();
});

final appPreferencesProvider = Provider<AppPreferences>((ref) {
  return AppPreferences(ref.watch(secureStorageProvider));
});

final userhashProvider = FutureProvider<String?>((ref) async {
  try {
    final value =
        (await ref.watch(secureStorageProvider).readUserhash())?.trim() ?? '';
    return value.isEmpty ? null : value;
  } catch (_) {
    return null;
  }
});

final sfxPlayerProvider = Provider<SfxPlayer>((ref) {
  final player = SfxPlayer();
  ref.onDispose(player.dispose);
  return player;
});

final catboxClientProvider = Provider<CatboxClient>((ref) {
  return CatboxClient(ref.watch(dioProvider));
});

final catboxAuthClientProvider = Provider<CatboxAuthClient>((ref) {
  return CatboxAuthClient();
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(
    ref.watch(catboxAuthClientProvider),
    ref.watch(secureStorageProvider),
    ref.watch(appPreferencesProvider),
  );
});

final authSessionProvider = FutureProvider<AuthSession?>((ref) async {
  return ref.watch(authRepositoryProvider).restore();
});

/// Daftar file milik akun catbox yang sedang login (dari halaman view.php).
final accountFilesProvider = FutureProvider<List<StoredFile>>((ref) async {
  final session = await ref.watch(authSessionProvider.future);
  if (session == null) return const <StoredFile>[];
  final cookie = (await ref.watch(secureStorageProvider).readCatboxSession())
          ?.trim() ??
      '';
  if (cookie.isEmpty) throw const Failure(FailureCode.sessionExpired);
  return ref.watch(catboxAuthClientProvider).fetchFiles(cookie);
});

/// Status sambutan per akun catbox yang sedang login.
final onboardingSeenProvider =
    AsyncNotifierProvider<OnboardingSeenNotifier, bool>(
      OnboardingSeenNotifier.new,
    );

/// Indeks tab utama (0 File/beranda, 1 Album, 2 Setting).
final homeTabProvider = NotifierProvider<HomeTabNotifier, int>(
  HomeTabNotifier.new,
);

class HomeTabNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void select(int index) {
    state = index;
  }
}

/// Bahasa aplikasi; null mengikuti bahasa perangkat.
final localeProvider = NotifierProvider<LocaleNotifier, Locale?>(
  LocaleNotifier.new,
);

class LocaleNotifier extends Notifier<Locale?> {
  LocaleNotifier([this._initial]);

  final Locale? _initial;

  @override
  Locale? build() => _initial;

  void setLocale(String code) {
    state = Locale(code);
    unawaited(ref.read(appPreferencesProvider).setLanguageCode(code));
  }
}

class OnboardingSeenNotifier extends AsyncNotifier<bool> {
  @override
  Future<bool> build() async {
    final session = await ref.watch(authSessionProvider.future);
    if (session == null) return false;
    return ref.watch(appPreferencesProvider).onboardingSeen(session.username);
  }

  Future<void> markSeen() async {
    final session = await ref.read(authSessionProvider.future);
    state = const AsyncData(true);
    if (session != null) {
      await ref
          .read(appPreferencesProvider)
          .setOnboardingSeen(session.username, true);
    }
  }
}

final uploadRepositoryProvider = Provider<UploadRepository>((ref) {
  return UploadRepository(
    ref.watch(catboxClientProvider),
    ref.watch(filesRepositoryProvider),
    ref.watch(secureStorageProvider),
  );
});

final fileDownloaderProvider = Provider<FileDownloader>((ref) {
  return FileDownloader(ref.watch(dioProvider));
});

final filesActionsProvider = Provider<FilesActions>((ref) {
  return FilesActionsRepository(
    ref.watch(catboxClientProvider),
    ref.watch(filesRepositoryProvider),
    ref.watch(secureStorageProvider),
    ref.watch(fileDownloaderProvider),
  );
});

final albumsActionsProvider = Provider<AlbumsActions>((ref) {
  return AlbumsActionsRepository(
    ref.watch(catboxClientProvider),
    ref.watch(albumsRepositoryProvider),
    ref.watch(secureStorageProvider),
  );
});

final settingsActionsProvider = Provider<SettingsActions>((ref) {
  return SettingsActionsRepository(ref.watch(filesRepositoryProvider));
});

final appInfoProvider = FutureProvider<AppInfo>((ref) async {
  try {
    final info = await PackageInfo.fromPlatform();
    return AppInfo(
      packageName: info.packageName,
      version: info.version,
      buildNumber: info.buildNumber,
    );
  } catch (_) {
    return const AppInfo(
      packageName: AppConstants.packageName,
      version: AppConstants.appVersion,
      buildNumber: '',
    );
  }
});

final shareUploadRepositoryProvider = Provider<ShareUploadRepository>((ref) {
  return ShareUploadRepositoryImpl(
    ref.watch(catboxClientProvider),
    ref.watch(filesRepositoryProvider),
    ref.watch(secureStorageProvider),
  );
});

/// Mode tema aplikasi (system/light/dark), disimpan di preferensi.
final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(
  () => ThemeModeNotifier(),
);

class ThemeModeNotifier extends Notifier<ThemeMode> {
  ThemeModeNotifier([this._initial = ThemeMode.system]);

  final ThemeMode _initial;

  @override
  ThemeMode build() => _initial;

  void setMode(ThemeMode mode) {
    state = mode;
    unawaited(
      ref.read(appPreferencesProvider).setThemeMode(themeModeToString(mode)),
    );
  }
}

/// Status bisu suara, disimpan di preferensi.
final muteProvider = NotifierProvider<MuteNotifier, bool>(MuteNotifier.new);

class MuteNotifier extends Notifier<bool> {
  @override
  bool build() => ref.watch(sfxPlayerProvider).muted;

  Future<void> setMuted(bool value) async {
    ref.read(sfxPlayerProvider).setMuted(value);
    state = value;
    await ref.read(appPreferencesProvider).setMuted(value);
  }
}
