import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:meong/design_system/components/file_preview.dart';
import 'package:meong/design_system/components/file_tile.dart';

void main() {
  testWidgets('FileTile menampilkan nama, ukuran, dan ekstensi', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 180,
            height: 260,
            child: FileTile(
              url: 'https://files.catbox.moe/q7b1ne.zip',
              name: 'q7b1ne.zip',
              sizeLabel: '12 MB',
              kind: FileVisualKind.other,
              extension: 'zip',
              onTap: () {},
            ),
          ),
        ),
      ),
    );

    expect(find.text('q7b1ne.zip'), findsOneWidget);
    expect(find.text('12 MB'), findsOneWidget);
    expect(find.text('ZIP'), findsOneWidget);
  });
}
