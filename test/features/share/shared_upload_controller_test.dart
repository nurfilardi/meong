import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meong/app/di.dart';
import 'package:meong/core/database/stored_file.dart';
import 'package:meong/core/error/failure.dart';
import 'package:meong/core/utils/file_category.dart';
import 'package:meong/features/share/domain/share_upload_repository.dart';
import 'package:meong/features/share/domain/shared_intent.dart';
import 'package:meong/features/share/presentation/controllers/shared_upload_controller.dart';

class _FakeShareUpload implements ShareUploadRepository {
  final uploadedFiles = <String>[];
  final uploadedUrls = <String>[];
  Failure? failure;

  @override
  Future<StoredFile> uploadFile(
    SharedFileInput input, {
    required void Function(double progress) onProgress,
  }) async {
    onProgress(0.5);
    uploadedFiles.add(input.name);
    return StoredFile(
      id: 1,
      url: 'https://files.catbox.moe/${input.name}',
      name: input.name,
      fileName: 'stored-${input.name}',
      sizeBytes: 10,
      category: FileCategory.image,
      createdAt: DateTime.utc(2026, 12, 22),
    );
  }

  @override
  Future<StoredFile> uploadUrl(
    String url, {
    required void Function(double progress) onProgress,
  }) async {
    final error = failure;
    if (error != null) throw error;
    uploadedUrls.add(url);
    return StoredFile(
      id: 2,
      url: 'https://files.catbox.moe/linked',
      name: 'linked',
      fileName: 'linked',
      sizeBytes: 0,
      category: FileCategory.other,
      createdAt: DateTime.utc(2026, 12, 22),
    );
  }
}

ProviderContainer _container(_FakeShareUpload fake) {
  final container = ProviderContainer(
    overrides: [shareUploadRepositoryProvider.overrideWithValue(fake)],
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  test('mengunggah semua file share berurutan', () async {
    final fake = _FakeShareUpload();
    final container = _container(fake);
    final controller = container.read(sharedUploadControllerProvider.notifier);

    await controller.handle(
      const SharedIntentData(
        files: [
          SharedFileInput(path: '/cache/a.jpg', name: 'a.jpg'),
          SharedFileInput(path: '/cache/b.png', name: 'b.png'),
        ],
      ),
    );

    final state = container.read(sharedUploadControllerProvider);
    expect(state, isA<SharedUploadDone>());
    expect((state as SharedUploadDone).files, hasLength(2));
    expect(fake.uploadedFiles, ['a.jpg', 'b.png']);
  });

  test('teks share berupa URL diunggah lewat url upload', () async {
    final fake = _FakeShareUpload();
    final container = _container(fake);
    final controller = container.read(sharedUploadControllerProvider.notifier);

    await controller.handle(
      const SharedIntentData(text: 'https://example.com/foto.jpg'),
    );

    expect(
      container.read(sharedUploadControllerProvider),
      isA<SharedUploadDone>(),
    );
    expect(fake.uploadedUrls, ['https://example.com/foto.jpg']);
  });

  test('kegagalan teks non-URL menjadi SharedUploadFailed', () async {
    final fake = _FakeShareUpload()
      ..failure = const Failure(FailureCode.invalidUrl);
    final container = _container(fake);
    final controller = container.read(sharedUploadControllerProvider.notifier);

    await controller.handle(const SharedIntentData(text: 'bukan url'));

    final state = container.read(sharedUploadControllerProvider);
    expect(state, isA<SharedUploadFailed>());
    expect((state as SharedUploadFailed).failure.code, FailureCode.invalidUrl);
  });
}
