import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meong/app/app.dart';

void main() {
  testWidgets('menampilkan nama aplikasi dan tagline', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: MeongApp()));
    await tester.pumpAndSettle();

    expect(find.text('Meong'), findsOneWidget);
    expect(find.text('Unofficial catbox.moe client'), findsOneWidget);
  });
}
