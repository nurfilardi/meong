import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meong/app/app.dart';
import 'package:meong/app/di.dart';
import 'package:meong/core/database/album.dart';
import 'package:meong/core/database/stored_file.dart';
import 'package:meong/core/utils/file_category.dart';
import 'package:meong/design_system/components/m_chip.dart';
import 'package:meong/features/albums/presentation/controllers/albums_controller.dart';
import 'package:meong/features/files/presentation/controllers/files_controller.dart';

void main() {
  testWidgets('menampilkan halaman file kosong dan filter', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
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

    expect(find.text('Meong'), findsOneWidget);
    expect(find.text('No files yet'), findsOneWidget);
    expect(find.text('All'), findsOneWidget);
    expect(find.text('Photos'), findsOneWidget);

    await tester.tap(find.text('Photos'));
    await tester.pumpAndSettle();

    final chip = tester.widget<MChip>(find.widgetWithText(MChip, 'Photos'));
    expect(chip.selected, isTrue);
  });

  testWidgets('menampilkan file dari riwayat', (tester) async {
    final files = <StoredFile>[
      StoredFile(
        id: 1,
        url: 'https://files.catbox.moe/abc123.jpg',
        name: 'foto.jpg',
        fileName: 'abc123.jpg',
        sizeBytes: 2 * 1024 * 1024,
        category: FileCategory.image,
        createdAt: DateTime.utc(2026, 12, 22),
      ),
    ];

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          filesHistoryProvider.overrideWith(
            (ref) => Stream<List<StoredFile>>.value(files),
          ),
          albumsProvider.overrideWith(
            (ref) => Stream<List<Album>>.value(const []),
          ),
        ],
        child: const MeongApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('foto.jpg'), findsOneWidget);
    expect(find.text('2 MB'), findsOneWidget);
    expect(find.text('1 file'), findsOneWidget);

    await tester.tap(find.text('Videos'));
    await tester.pumpAndSettle();
    expect(find.text('No files match this filter.'), findsOneWidget);
  });
}
