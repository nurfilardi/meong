import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:meong/app/app.dart';
import 'package:meong/app/di.dart';
import 'package:meong/core/audio/sfx_player.dart';
import 'package:meong/core/auth/auth_session.dart';
import 'package:meong/core/config/app_info.dart';
import 'package:meong/core/config/constants.dart';
import 'package:meong/core/database/album.dart';
import 'package:meong/core/database/stored_file.dart';
import 'package:meong/core/storage/app_preferences.dart';
import 'package:meong/core/storage/secure_storage.dart';
import 'package:meong/features/albums/presentation/controllers/albums_controller.dart';
import 'package:meong/features/files/presentation/controllers/files_controller.dart';
import 'package:meong/features/settings/domain/settings_actions.dart';

class _FakePrefs extends AppPreferences {
  _FakePrefs() : super(SecureStorage());

  String? theme;
  bool mutedValue = false;

  @override
  Future<String?> themeMode() async => theme;

  @override
  Future<void> setThemeMode(String value) async {
    theme = value;
  }

  @override
  Future<bool> muted() async => mutedValue;

  @override
  Future<void> setMuted(bool value) async {
    mutedValue = value;
  }
}

class _FakeSfx extends SfxPlayer {
  final changes = <bool>[];

  @override
  void setMuted(bool value) {
    super.setMuted(value);
    changes.add(value);
  }
}

class _FakeSettingsActions implements SettingsActions {
  bool exportResult = true;
  int? importResult = 2;
  final opened = <String>[];

  @override
  Future<bool> exportBackup() async => exportResult;

  @override
  Future<int?> importBackup() async => importResult;

  @override
  Future<bool> openLink(String url) async {
    opened.add(url);
    return true;
  }
}

Future<void> _pump(
  WidgetTester tester, {
  required _FakePrefs prefs,
  required _FakeSfx sfx,
  required _FakeSettingsActions actions,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        appPreferencesProvider.overrideWithValue(prefs),
        sfxPlayerProvider.overrideWithValue(sfx),
        settingsActionsProvider.overrideWithValue(actions),
        authSessionProvider.overrideWith(
          (ref) async => const AuthSession(username: 'filzdev'),
        ),
        appInfoProvider.overrideWith(
          (ref) async => const AppInfo(
            packageName: AppConstants.packageName,
            version: AppConstants.appVersion,
            buildNumber: '5',
          ),
        ),
        userhashProvider.overrideWith((ref) async => 'secret123'),
        filesHistoryProvider.overrideWith(
          (ref) => Stream<List<StoredFile>>.value(const []),
        ),
        albumsProvider.overrideWith(
          (ref) => Stream<List<Album>>.value(const []),
        ),
      ],
      child: const MeongApp(),
    ),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.byIcon(Icons.settings_rounded));
  await tester.pumpAndSettle();
}

Future<void> _back(WidgetTester tester) async {
  await tester.tap(find.byIcon(Icons.arrow_back_rounded));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('kategori setting: tampilan, cadangan, dan tentang', (
    tester,
  ) async {
    final prefs = _FakePrefs();
    final sfx = _FakeSfx();
    final actions = _FakeSettingsActions();
    await _pump(tester, prefs: prefs, sfx: sfx, actions: actions);

    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('Catbox account'), findsOneWidget);
    expect(find.text('Appearance'), findsOneWidget);
    expect(find.text('Backup'), findsOneWidget);
    expect(find.text('About app'), findsOneWidget);

    await tester.tap(find.text('Appearance'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    expect(prefs.theme, 'dark');
    expect(
      Theme.of(tester.element(find.text('Dark'))).brightness,
      Brightness.dark,
    );

    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(sfx.changes, [true]);
    expect(prefs.mutedValue, isTrue);
    await _back(tester);

    await tester.tap(find.text('Backup'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Export JSON'));
    await tester.pumpAndSettle();
    expect(find.text('Backup saved.'), findsOneWidget);

    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Import JSON'));
    await tester.pumpAndSettle();
    expect(find.text('2 files imported.'), findsOneWidget);
    await _back(tester);

    await tester.tap(find.text('About app'));
    await tester.pumpAndSettle();
    expect(find.text('Nurfil Ardi'), findsOneWidget);
    expect(find.text('MIT License'), findsOneWidget);
    expect(find.byIcon(Icons.pets_rounded), findsNothing);
    await _back(tester);

    await tester.tap(find.text('Catbox account'));
    await tester.pumpAndSettle();
    expect(find.text('filzdev'), findsOneWidget);
    expect(find.text('Sign out'), findsOneWidget);
  });

  testWidgets('putar ulang sambutan dari kategori tampilan', (tester) async {
    final prefs = _FakePrefs();
    final sfx = _FakeSfx();
    final actions = _FakeSettingsActions();
    await _pump(tester, prefs: prefs, sfx: sfx, actions: actions);

    await tester.tap(find.text('Appearance'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Replay welcome'));
    await tester.pumpAndSettle();
    expect(find.text('Skip'), findsNothing);
    expect(find.text('Tap the box'), findsOneWidget);
  });
}
