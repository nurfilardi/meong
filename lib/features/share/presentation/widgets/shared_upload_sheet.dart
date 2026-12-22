import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:meong/design_system/components/m_sheet.dart';
import 'package:meong/features/share/presentation/controllers/shared_upload_controller.dart';
import 'package:meong/features/share/presentation/widgets/shared_upload_views.dart';

Future<void> showSharedUploadSheet(BuildContext context) {
  return showMSheet<void>(
    context,
    builder: (_) => const SharedUploadSheet(),
  );
}

class SharedUploadSheet extends ConsumerWidget {
  const SharedUploadSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(sharedUploadControllerProvider);
    return switch (state) {
      SharedUploadIdle() => const SizedBox.shrink(),
      SharedUploadWorking(
        :final fileName,
        :final current,
        :final total,
        :final progress,
      ) =>
        SharedUploadWorkingView(
          fileName: fileName,
          current: current,
          total: total,
          progress: progress,
        ),
      SharedUploadDone(:final files) => SharedUploadDoneView(files: files),
      SharedUploadFailed(:final failure) => SharedUploadFailedView(
        failure: failure,
      ),
    };
  }
}
