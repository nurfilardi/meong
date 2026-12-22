import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meong/app/app.dart';
import 'package:meong/design_system/components/m_chip.dart';

void main() {
  testWidgets('menampilkan halaman file kosong dan filter', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: MeongApp()));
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
}
