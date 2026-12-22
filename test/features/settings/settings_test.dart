import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:meong/app/app.dart';
import 'package:meong/app/di.dart';
import 'package:meong/core/audio/sfx_player.dart';
import 'package:meong/core/database/album.dart';
import 'package:meong/core/database/stored_file.dart';
import 'package:meong/core/storage/app_preferences.dart';
import 'package:meong/core/storage/secure_storage.dart';
import 'package:meong/features/albums/presentation/controllers/albums_controller.dart';
import 'package:meong/features/files/presentation/controllers/files_controller.dart';
import 'package:meong/features/settings/domain/account_actions.dart';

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

class _FakeAccountActions implements AccountActions {
  String? saved;
  String? cleared;
  bool exportResult = true;
  int? importResult = 2;

  @override
  Future<void> saveUserhash(String value) async {
    saved = value;
  }

  @override
  Future<void> clearUserhash() async {
    cleared = 'cleared';
  }

  @override
  Future<bool> exportBackup() async => exportResult;

  @override
  Future<int?> importBackup() async => importResult;
}

Future<void> _pump(
  WidgetTester tester, {
  required _FakePrefs prefs,
  required _FakeSfx sfx,
  required _FakeAccountActions actions,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        appPreferencesProvider.overrideWithValue(prefs),
        sfxPlayerProvider.overrideWithValue(sfx),
        accountActionsProvider.overrideWithValue(actions),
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
  await tester.tap(find.byIcon(Icons.person_outline_rounded));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('tema gelap, mute, userhash, dan cadangan', (tester) async {
    final prefs = _FakePrefs();
    final sfx = _FakeSfx();
    final actions = _FakeAccountActions();
    await _pump(tester, prefs: prefs, sfx: sfx, actions: actions);

    expect(find.text('Account'), findsOneWidget);

    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    expect(prefs.theme, 'dark');
    expect(
      Theme.of(tester.element(find.text('Account'))).brightness,
      Brightness.dark,
    );

    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(sfx.changes, [true]);
    expect(prefs.mutedValue, isTrue);

    await tester.enterText(find.byType(TextField), 'newhash');
    await tester.tap(find.text('Save userhash'));
    await tester.pumpAndSettle();
    expect(actions.saved, 'newhash');
    expect(find.text('Userhash saved.'), findsOneWidget);

    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Export JSON'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Export JSON'));
    await tester.pumpAndSettle();
    expect(find.text('Backup saved.'), findsOneWidget);

    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Import JSON'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Import JSON'));
    await tester.pumpAndSettle();
    expect(find.text('2 files imported.'), findsOneWidget);
  });

  testWidgets('putar ulang sambutan membuka halaman onboarding', (
    tester,
  ) async {
    final prefs = _FakePrefs();
    final sfx = _FakeSfx();
    final actions = _FakeAccountActions();
    await _pump(tester, prefs: prefs, sfx: sfx, actions: actions);

    await tester.tap(find.text('Replay welcome'));
    await tester.pumpAndSettle();
    expect(find.text('Skip'), findsOneWidget);
    expect(find.text('Tap the box'), findsOneWidget);
  });
}
