import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:meong/app/app.dart';
import 'package:meong/app/di.dart';
import 'package:meong/core/database/album.dart';
import 'package:meong/core/database/stored_file.dart';
import 'package:meong/core/utils/file_category.dart';
import 'package:meong/features/albums/domain/albums_actions.dart';
import 'package:meong/features/albums/presentation/controllers/albums_controller.dart';

class _FakeAlbumsActions implements AlbumsActions {
  String? title;
  List<StoredFile> files = const [];
  int? removedId;

  @override
  Future<Album> create({
    required String title,
    required String description,
    required List<StoredFile> files,
  }) async {
    this.title = title;
    this.files = files;
    return Album(
      id: 1,
      title: title,
      description: description,
      url: 'https://catbox.moe/c/abc',
      fileNames: files.map((file) => file.fileName).toList(),
      createdAt: DateTime.utc(2026, 12, 22),
    );
  }

  @override
  Future<void> removeLocal(int id) async {
    removedId = id;
  }

  @override
  Future<Album> importUrl(String url) async {
    return Album(
      id: 2,
      title: 'Imported',
      description: '',
      url: url,
      fileNames: const ['a.jpg'],
      createdAt: DateTime.utc(2026, 12, 22),
    );
  }
}

StoredFile _file() {
  return StoredFile(
    id: 1,
    url: 'https://files.catbox.moe/abc.jpg',
    name: 'foto.jpg',
    fileName: 'abc.jpg',
    sizeBytes: 1024,
    category: FileCategory.image,
    createdAt: DateTime.utc(2026, 12, 22),
  );
}

Future<void> _pump(
  WidgetTester tester, {
  required _FakeAlbumsActions actions,
  required List<Album> albums,
  required bool hasUserhash,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        albumsActionsProvider.overrideWithValue(actions),
        albumsProvider.overrideWith((ref) => Stream.value(albums)),
        albumFilesProvider.overrideWith(
          (ref) => Stream<List<StoredFile>>.value([_file()]),
        ),
        accountFilesProvider.overrideWith((ref) async => const <StoredFile>[]),
        userhashProvider.overrideWith(
          (ref) async => hasUserhash ? 'hash' : null,
        ),
      ],
      child: const MeongApp(),
    ),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.byIcon(Icons.folder_outlined));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('menampilkan album dan detail album', (tester) async {
    final actions = _FakeAlbumsActions();
    final album = Album(
      id: 3,
      title: 'Liburan',
      description: 'Pantai',
      url: 'https://catbox.moe/c/xyz',
      fileNames: const ['a.jpg', 'b.jpg'],
      createdAt: DateTime.utc(2026, 12, 22),
    );
    await _pump(tester, actions: actions, albums: [album], hasUserhash: true);

    expect(find.text('Liburan'), findsOneWidget);
    expect(find.text('2 files'), findsOneWidget);

    await tester.tap(find.text('Liburan'));
    await tester.pumpAndSettle();
    expect(find.text('Pantai'), findsOneWidget);
    expect(find.text('https://catbox.moe/c/xyz'), findsOneWidget);
  });

  testWidgets('form album butuh userhash', (tester) async {
    final actions = _FakeAlbumsActions();
    await _pump(tester, actions: actions, albums: const [], hasUserhash: false);

    await tester.tap(find.text('New album'));
    await tester.pumpAndSettle();
    expect(
      find.text('Set your catbox userhash in Settings to create albums.'),
      findsOneWidget,
    );
  });

  testWidgets('membuat album dari file terpilih', (tester) async {
    final actions = _FakeAlbumsActions();
    await _pump(tester, actions: actions, albums: const [], hasUserhash: true);

    await tester.tap(find.text('New album'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Liburan');
    await tester.tap(find.text('foto.jpg'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Create'));
    await tester.pumpAndSettle();

    expect(actions.title, 'Liburan');
    expect(actions.files, hasLength(1));
    expect(find.text('Album created.'), findsOneWidget);
  });
}
