import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meong/app/app.dart';
import 'package:meong/app/di.dart';
import 'package:meong/core/database/album.dart';
import 'package:meong/core/database/stored_file.dart';
import 'package:meong/core/utils/file_category.dart';
import 'package:meong/features/albums/presentation/controllers/albums_controller.dart';

void main() {
  testWidgets('menampilkan halaman file kosong', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          accountVideosProvider.overrideWith((ref) async => const []),
          albumsProvider.overrideWith(
            (ref) => Stream<List<Album>>.value(const []),
          ),
        ],
        child: const MeongApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Meong'), findsOneWidget);
    expect(find.text('No videos yet'), findsOneWidget);
  });

  testWidgets('menampilkan file dari riwayat', (tester) async {
    final files = <StoredFile>[
      StoredFile(
        id: 0,
        url: 'https://files.catbox.moe/abc123.mp4',
        name: 'video.mp4',
        fileName: 'abc123.mp4',
        sizeBytes: 2 * 1024 * 1024,
        category: FileCategory.video,
        createdAt: DateTime.utc(2026, 12, 22),
      ),
    ];

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          accountVideosProvider.overrideWith((ref) async => files),
          albumsProvider.overrideWith(
            (ref) => Stream<List<Album>>.value(const []),
          ),
        ],
        child: const MeongApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('video.mp4'), findsOneWidget);
    expect(find.text('2 MB'), findsOneWidget);
    expect(find.text('1 file'), findsOneWidget);
  });
}
