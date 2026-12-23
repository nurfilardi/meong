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
import 'package:meong/features/onboarding/data/onboarding_picker.dart';
import 'package:meong/design_system/components/meong_mascot.dart';
import 'package:meong/design_system/components/m_button.dart';

class _FakePrefs extends AppPreferences {
  _FakePrefs() : super(SecureStorage());

}

class _FakeSfx extends SfxPlayer {
  final played = <Sfx>[];

  @override
  Future<void> play(Sfx sound) async {
    played.add(sound);
  }
}

class _FakePicker extends OnboardingPicker {
  @override
  Future<String?> pickFileName() async => 'foto.jpg';
}

Future<void> _pumpFirstRun(
  WidgetTester tester,
  _FakePrefs prefs,
  _FakeSfx sfx,
) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        appPreferencesProvider.overrideWithValue(prefs),
        sfxPlayerProvider.overrideWithValue(sfx),
        onboardingPickerProvider.overrideWithValue(_FakePicker()),
        accountFilesProvider.overrideWith((ref) async => const <StoredFile>[]),
        albumsProvider.overrideWith(
          (ref) => Stream<List<Album>>.value(const <Album>[]),
        ),
      ],
      child: const MeongApp(showOnboarding: true),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('sambutan tidak bisa dilewati', (tester) async {
    final prefs = _FakePrefs();
    final sfx = _FakeSfx();
    await _pumpFirstRun(tester, prefs, sfx);

    expect(find.text('Skip'), findsNothing);
    expect(find.text('Tap the cat'), findsOneWidget);
    expect(sfx.played, isEmpty);
  });

  testWidgets('alur lengkap: klik maskot, beri makan, pilih file, konfeti', (
    tester,
  ) async {
    final prefs = _FakePrefs();
    final sfx = _FakeSfx();
    await _pumpFirstRun(tester, prefs, sfx);

    expect(find.text('Tap the cat'), findsOneWidget);
    await tester.tap(find.byType(MeongMascot));
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();
    expect(find.text('Feed me'), findsWidgets);
    expect(sfx.played, containsAll(<Sfx>[Sfx.open, Sfx.pop]));

    await tester.tap(find.widgetWithText(MButton, 'Feed me'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(MButton, 'Choose file'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 400));
    expect(sfx.played, contains(Sfx.success));
    expect(find.text('Your link is ready to share'), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.text('No files yet'), findsOneWidget);
  });
}
