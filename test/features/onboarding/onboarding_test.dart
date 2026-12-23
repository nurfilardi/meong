import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meong/app/app.dart';
import 'package:meong/app/di.dart';
import 'package:meong/core/audio/sfx_player.dart';
import 'package:meong/core/auth/auth_session.dart';
import 'package:meong/core/database/album.dart';
import 'package:meong/core/database/stored_file.dart';
import 'package:meong/core/storage/app_preferences.dart';
import 'package:meong/core/storage/secure_storage.dart';
import 'package:meong/features/albums/presentation/controllers/albums_controller.dart';
import 'package:meong/core/utils/file_category.dart';
import 'package:meong/features/upload/domain/upload_source.dart';
import 'package:meong/features/upload/presentation/controllers/upload_controller.dart';
import 'package:meong/design_system/components/meong_mascot.dart';
import 'package:meong/design_system/components/m_button.dart';

class _FakePrefs extends AppPreferences {
  _FakePrefs() : super(SecureStorage());

  final seenAccounts = <String>{};

  @override
  Future<bool> onboardingSeen(String username) async =>
      seenAccounts.contains(username);

  @override
  Future<void> setOnboardingSeen(String username, bool value) async {
    if (value) {
      seenAccounts.add(username);
    } else {
      seenAccounts.remove(username);
    }
  }
}

class _FakeSfx extends SfxPlayer {
  final played = <Sfx>[];

  @override
  Future<void> play(Sfx sound) async {
    played.add(sound);
  }
}

class _FakeUploadController extends UploadController {
  @override
  UploadState build() => const UploadIdle();

  @override
  Future<void> pick(UploadSource source) async {
    state = UploadSuccess(
      StoredFile(
        id: 1,
        url: 'https://files.catbox.moe/foto.jpg',
        name: 'foto.jpg',
        fileName: 'foto.jpg',
        sizeBytes: 1024,
        category: FileCategory.image,
        createdAt: DateTime.utc(2026, 12, 22),
      ),
    );
  }

  @override
  Future<void> uploadUrl(String url) async {}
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
        authSessionProvider.overrideWith(
          (ref) async => const AuthSession(username: 'filzdev'),
        ),
        sfxPlayerProvider.overrideWithValue(sfx),
        uploadControllerProvider.overrideWith(_FakeUploadController.new),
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
    await tester.tap(find.text('File'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 400));
    expect(sfx.played, contains(Sfx.success));
    expect(find.text('Your link is ready to share'), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(prefs.seenAccounts, contains('filzdev'));
    expect(find.text('No files yet'), findsOneWidget);
  });
}
