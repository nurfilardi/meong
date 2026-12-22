import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:meong/core/database/stored_file.dart';
import 'package:meong/core/error/failure.dart';
import 'package:meong/design_system/components/m_button.dart';
import 'package:meong/design_system/components/m_sheet.dart';
import 'package:meong/design_system/tokens/colors.dart';
import 'package:meong/design_system/tokens/radius.dart';
import 'package:meong/design_system/tokens/spacing.dart';
import 'package:meong/features/share/presentation/controllers/shared_upload_controller.dart';
import 'package:meong/l10n/generated/app_localizations.dart';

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
        _WorkingView(
          fileName: fileName,
          current: current,
          total: total,
          progress: progress,
        ),
      SharedUploadDone(:final files) => _DoneView(files: files),
      SharedUploadFailed(:final failure) => _FailedView(failure: failure),
    };
  }
}

class _WorkingView extends StatelessWidget {
  const _WorkingView({
    required this.fileName,
    required this.current,
    required this.total,
    required this.progress,
  });

  final String fileName;
  final int current;
  final int total;
  final double progress;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.sharedUploading(current, total), style: textTheme.titleLarge),
        const SizedBox(height: AppSpacing.sm),
        Text(
          fileName,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: textTheme.bodyMedium?.copyWith(color: palette.mute),
        ),
        const SizedBox(height: AppSpacing.xl),
        ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.pill),
          child: LinearProgressIndicator(
            value: progress > 0 ? progress : null,
            minHeight: 8,
            backgroundColor: palette.line,
            color: palette.accent,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          l10n.uploadProgress((progress * 100).round()),
          style: textTheme.bodySmall?.copyWith(color: palette.mute),
        ),
      ],
    );
  }
}

class _DoneView extends ConsumerWidget {
  const _DoneView({required this.files});

  final List<StoredFile> files;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: palette.butter,
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.check_rounded, size: 32, color: palette.ink),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(
          l10n.sharedDoneTitle(files.length),
          textAlign: TextAlign.center,
          style: textTheme.titleLarge,
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          l10n.sharedDoneBody,
          textAlign: TextAlign.center,
          style: textTheme.bodyMedium?.copyWith(color: palette.mute),
        ),
        const SizedBox(height: AppSpacing.md),
        ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 140),
          child: ListView.separated(
            shrinkWrap: true,
            itemCount: files.length,
            separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.xs),
            itemBuilder: (context, index) => SelectableText(
              files[index].url,
              style: textTheme.bodySmall?.copyWith(color: palette.ink),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        MButton(
          label: l10n.uploadDone,
          onPressed: () {
            ref.read(sharedUploadControllerProvider.notifier).reset();
            Navigator.of(context).pop();
          },
        ),
      ],
    );
  }
}

class _FailedView extends ConsumerWidget {
  const _FailedView({required this.failure});

  final Failure failure;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: palette.coral.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.error_outline_rounded,
              size: 32,
              color: palette.coral,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(
          l10n.uploadFailedTitle,
          textAlign: TextAlign.center,
          style: textTheme.titleLarge,
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          failure.message(l10n),
          textAlign: TextAlign.center,
          style: textTheme.bodyMedium?.copyWith(color: palette.mute),
        ),
        const SizedBox(height: AppSpacing.xl),
        MButton(
          label: l10n.uploadDone,
          onPressed: () {
            ref.read(sharedUploadControllerProvider.notifier).reset();
            Navigator.of(context).pop();
          },
        ),
      ],
    );
  }
}
