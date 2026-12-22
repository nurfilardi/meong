import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:meong/app/di.dart';
import 'package:meong/core/database/stored_file.dart';
import 'package:meong/core/error/failure.dart';
import 'package:meong/features/upload/domain/upload_source.dart';

sealed class UploadState {
  const UploadState();
}

final class UploadIdle extends UploadState {
  const UploadIdle();
}

final class UploadPicking extends UploadState {
  const UploadPicking();
}

final class UploadInProgress extends UploadState {
  const UploadInProgress({required this.fileName, required this.progress});

  final String fileName;
  final double progress;
}

final class UploadSuccess extends UploadState {
  const UploadSuccess(this.file);

  final StoredFile file;
}

final class UploadFailure extends UploadState {
  const UploadFailure(this.failure);

  final Failure failure;
}

final uploadControllerProvider = NotifierProvider<UploadController, UploadState>(
  UploadController.new,
);

class UploadController extends Notifier<UploadState> {
  @override
  UploadState build() => const UploadIdle();

  void resetIfFinished() {
    if (state is UploadSuccess || state is UploadFailure) {
      state = const UploadIdle();
    }
  }

  void reset() {
    state = const UploadIdle();
  }

  Future<void> pick(UploadSource source) async {
    state = const UploadPicking();
    try {
      final file = await ref
          .read(uploadRepositoryProvider)
          .pickAndUpload(
            source,
            onPicked: (name) {
              state = UploadInProgress(fileName: name, progress: 0);
            },
            onProgress: _updateProgress,
          );
      if (file == null) {
        state = const UploadIdle();
        return;
      }
      state = UploadSuccess(file);
      ref.invalidate(accountVideosProvider);
    } on Failure catch (failure) {
      state = UploadFailure(failure);
    } catch (_) {
      state = const UploadFailure(Failure(FailureCode.unknown));
    }
  }

  Future<void> uploadUrl(String url) async {
    state = UploadInProgress(fileName: url, progress: 0);
    try {
      final file = await ref
          .read(uploadRepositoryProvider)
          .uploadFromUrl(url, onProgress: _updateProgress);
      state = UploadSuccess(file);
      ref.invalidate(accountVideosProvider);
    } on Failure catch (failure) {
      state = UploadFailure(failure);
    } catch (_) {
      state = const UploadFailure(Failure(FailureCode.unknown));
    }
  }

  void _updateProgress(double value) {
    final current = state;
    if (current is UploadInProgress) {
      state = UploadInProgress(
        fileName: current.fileName,
        progress: value.clamp(0.0, 1.0).toDouble(),
      );
    }
  }
}
