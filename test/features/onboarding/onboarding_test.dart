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
import 'package:meong/features/onboarding/presentation/widgets/cat_box.dart';
import 'package:meong/features/onboarding/presentation/widgets/drag_file_card.dart';

class _FakePrefs extends AppPreferences {
  _FakePrefs() : super(SecureStorage());

  bool seen = false;
  String name = '';

  @override
  Future<bool> onboardingSeen() async => seen;

  @override
  Future<void> setOnboardingSeen(bool value) async {
    seen = value;
  }

  @override
  Future<void> setUserName(String value) async {
    name = value;
  }
}

class _FakeSfx extends SfxPlayer {
  final played = <Sfx>[];

  @override
  Future<void> play(Sfx sound) async {
    played.add(sound);
  }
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
        filesHistoryProvider.overrideWith(
          (ref) => Stream<List<StoredFile>>.value(const <StoredFile>[]),
        ),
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
  testWidgets('lewati sambutan menandai selesai dan membuka halaman file', (
    tester,
  ) async {
    final prefs = _FakePrefs();
    final sfx = _FakeSfx();
    await _pumpFirstRun(tester, prefs, sfx);

    expect(find.text('Skip'), findsOneWidget);
    expect(find.text('Tap the box'), findsOneWidget);
    expect(sfx.played, isEmpty);

    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    expect(prefs.seen, isTrue);
    expect(find.text('No files yet'), findsOneWidget);
  });

  testWidgets('alur lengkap: buka kotak, isi nama, seret file, konfeti', (
    tester,
  ) async {
    final prefs = _FakePrefs();
    final sfx = _FakeSfx();
    await _pumpFirstRun(tester, prefs, sfx);

    await tester.tap(find.byType(CatBox));
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();
    expect(find.text('What should we call you?'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
    expect(sfx.played, containsAll(<Sfx>[Sfx.open, Sfx.pop]));

    await tester.enterText(find.byType(TextField), 'Budi');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(find.text('Hi, Budi'), findsOneWidget);
    expect(prefs.name, 'Budi');
    expect(sfx.played, contains(Sfx.swipe));

    await tester.tap(find.byType(DragFileCard));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(sfx.played, contains(Sfx.success));
    expect(find.text('Your link is ready to share'), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(prefs.seen, isTrue);
    expect(find.text('No files yet'), findsOneWidget);
  });
}
