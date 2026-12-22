import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:meong/app/di.dart';
import 'package:meong/core/database/stored_file.dart';
import 'package:meong/core/error/failure.dart';
import 'package:meong/features/share/domain/shared_intent.dart';

sealed class SharedUploadState {
  const SharedUploadState();
}

final class SharedUploadIdle extends SharedUploadState {
  const SharedUploadIdle();
}

final class SharedUploadWorking extends SharedUploadState {
  const SharedUploadWorking({
    required this.fileName,
    required this.current,
    required this.total,
    required this.progress,
  });

  final String fileName;
  final int current;
  final int total;
  final double progress;
}

final class SharedUploadDone extends SharedUploadState {
  const SharedUploadDone(this.files);

  final List<StoredFile> files;
}

final class SharedUploadFailed extends SharedUploadState {
  const SharedUploadFailed(this.failure);

  final Failure failure;
}

final sharedUploadControllerProvider =
    NotifierProvider<SharedUploadController, SharedUploadState>(
      SharedUploadController.new,
    );

class SharedUploadController extends Notifier<SharedUploadState> {
  @override
  SharedUploadState build() => const SharedUploadIdle();

  void reset() {
    state = const SharedUploadIdle();
  }

  Future<void> handle(SharedIntentData data) async {
    if (!data.hasContent || state is SharedUploadWorking) return;
    final repository = ref.read(shareUploadRepositoryProvider);
    final stored = <StoredFile>[];
    try {
      final files = data.files;
      if (files.isNotEmpty) {
        for (var i = 0; i < files.length; i++) {
          final file = files[i];
          state = SharedUploadWorking(
            fileName: file.name,
            current: i + 1,
            total: files.length,
            progress: 0,
          );
          final result = await repository.uploadFile(
            file,
            onProgress: (progress) => _progress(progress),
          );
          stored.add(result);
        }
      } else {
        final text = data.text?.trim() ?? '';
        state = SharedUploadWorking(
          fileName: text,
          current: 1,
          total: 1,
          progress: 0,
        );
        final result = await repository.uploadUrl(
          text,
          onProgress: (progress) => _progress(progress),
        );
        stored.add(result);
      }
      ref.invalidate(accountVideosProvider);
      state = SharedUploadDone(stored);
    } on Failure catch (failure) {
      state = SharedUploadFailed(failure);
    } catch (_) {
      state = const SharedUploadFailed(Failure(FailureCode.unknown));
    }
  }

  void _progress(double value) {
    final current = state;
    if (current is! SharedUploadWorking) return;
    state = SharedUploadWorking(
      fileName: current.fileName,
      current: current.current,
      total: current.total,
      progress: value.clamp(0.0, 1.0).toDouble(),
    );
  }
}
