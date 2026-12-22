import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:meong/app/app.dart';
import 'package:meong/app/di.dart';
import 'package:meong/core/database/album.dart';
import 'package:meong/core/database/stored_file.dart';
import 'package:meong/core/error/failure.dart';
import 'package:meong/core/utils/file_category.dart';
import 'package:meong/design_system/components/m_button.dart';
import 'package:meong/design_system/components/file_tile.dart';
import 'package:meong/design_system/components/m_confirm_dialog.dart';
import 'package:meong/features/albums/presentation/controllers/albums_controller.dart';
import 'package:meong/features/files/domain/delete_outcome.dart';
import 'package:meong/features/files/domain/files_actions.dart';
import 'package:meong/features/files/presentation/controllers/files_controller.dart';

const _url = 'https://files.catbox.moe/abc123.jpg';

final _file = StoredFile(
  id: 1,
  url: _url,
  name: 'foto.jpg',
  fileName: 'abc123.jpg',
  sizeBytes: 2 * 1024 * 1024,
  category: FileCategory.image,
  createdAt: DateTime.utc(2026, 12, 22),
);

class _FakeFilesActions implements FilesActions {
  _FakeFilesActions({this.remote = true, this.failure});

  final bool remote;
  final Failure? failure;
  int deleteCalls = 0;

  @override
  Future<bool> canDeleteRemote() async => remote;

  @override
  Future<bool> download(StoredFile file) async => true;

  @override
  Future<DeleteOutcome> delete(StoredFile file) async {
    deleteCalls++;
    final error = failure;
    if (error != null) throw error;
    return remote ? DeleteOutcome.remoteAndLocal : DeleteOutcome.localOnly;
  }
}

Future<void> _pumpApp(
  WidgetTester tester,
  _FakeFilesActions actions,
) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        filesHistoryProvider.overrideWith(
          (ref) => Stream<List<StoredFile>>.value(<StoredFile>[_file]),
        ),
        filesActionsProvider.overrideWithValue(actions),
        albumsProvider.overrideWith(
          (ref) => Stream<List<Album>>.value(const []),
        ),
      ],
      child: const MeongApp(),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _openDetail(WidgetTester tester) async {
  await tester.tap(find.byType(FileTile));
  await tester.pumpAndSettle();
}

Future<void> _tapDelete(WidgetTester tester) async {
  final button = find.widgetWithText(MButton, 'Delete');
  await tester.ensureVisible(button);
  await tester.pumpAndSettle();
  await tester.tap(button);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('detail menampilkan preview, URL, dan salin link', (
    tester,
  ) async {
    final calls = <MethodCall>[];
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') calls.add(call);
      return null;
    });
    addTearDown(
      () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
    );

    await _pumpApp(tester, _FakeFilesActions());
    await _openDetail(tester);

    final urlText = tester.widget<SelectableText>(
      find.byType(SelectableText),
    );
    expect(urlText.data, _url);
    expect(find.text('JPG'), findsOneWidget);

    final copyButton = find.widgetWithText(MButton, 'Copy link');
    await tester.ensureVisible(copyButton);
    await tester.pumpAndSettle();
    await tester.tap(copyButton);
    await tester.pump();
    expect((calls.single.arguments as Map)['text'], _url);
    expect(find.text('Copied'), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
    expect(find.widgetWithText(MButton, 'Copy link'), findsOneWidget);
  });

  testWidgets('batal hapus tidak memanggil repository', (tester) async {
    final actions = _FakeFilesActions();
    await _pumpApp(tester, actions);
    await _openDetail(tester);

    await _tapDelete(tester);
    expect(find.text('Delete file?'), findsOneWidget);

    await tester.tap(find.byKey(mConfirmCancelKey));
    await tester.pumpAndSettle();

    expect(actions.deleteCalls, 0);
    expect(find.byType(SelectableText), findsOneWidget);
  });

  testWidgets('hapus dengan userhash menghapus remote lalu lokal', (
    tester,
  ) async {
    final actions = _FakeFilesActions();
    await _pumpApp(tester, actions);
    await _openDetail(tester);

    await _tapDelete(tester);
    await tester.tap(find.byKey(mConfirmAcceptKey));
    await tester.pumpAndSettle();

    expect(actions.deleteCalls, 1);
    expect(find.text('File deleted.'), findsOneWidget);
    expect(find.byType(SelectableText), findsNothing);
  });

  testWidgets('tanpa userhash hanya menghapus riwayat lokal', (tester) async {
    final actions = _FakeFilesActions(remote: false);
    await _pumpApp(tester, actions);
    await _openDetail(tester);

    await _tapDelete(tester);
    expect(find.text('Remove from device?'), findsOneWidget);

    await tester.tap(find.byKey(mConfirmAcceptKey));
    await tester.pumpAndSettle();

    expect(actions.deleteCalls, 1);
    expect(
      find.text('Local history removed. The file stays on catbox.moe.'),
      findsOneWidget,
    );
  });

  testWidgets('gagal hapus menampilkan pesan dan sheet tetap terbuka', (
    tester,
  ) async {
    final actions = _FakeFilesActions(
      failure: const Failure(FailureCode.deleteFailed),
    );
    await _pumpApp(tester, actions);
    await _openDetail(tester);

    await _tapDelete(tester);
    await tester.tap(find.byKey(mConfirmAcceptKey));
    await tester.pumpAndSettle();

    expect(actions.deleteCalls, 1);
    expect(find.text('Could not delete the file.'), findsOneWidget);
    expect(find.byType(SelectableText), findsOneWidget);
  });
}
