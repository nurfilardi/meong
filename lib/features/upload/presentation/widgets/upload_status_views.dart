import 'package:material_ui/material_ui.dart';
import 'package:meong/core/database/stored_file.dart';
import 'package:meong/core/error/failure.dart';
import 'package:meong/core/utils/clipboard_share.dart';
import 'package:meong/design_system/components/m_button.dart';
import 'package:meong/design_system/tokens/colors.dart';
import 'package:meong/design_system/tokens/radius.dart';
import 'package:meong/design_system/tokens/spacing.dart';
import 'package:meong/l10n/generated/app_localizations.dart';

class UploadPickingView extends StatelessWidget {
  const UploadPickingView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(l10n.uploadTitle, style: textTheme.titleLarge),
        const SizedBox(height: AppSpacing.xl),
        CircularProgressIndicator(strokeWidth: 3, color: palette.accent),
        const SizedBox(height: AppSpacing.lg),
        Text(
          l10n.uploadPicking,
          style: textTheme.bodyMedium?.copyWith(color: palette.mute),
        ),
      ],
    );
  }
}

class UploadProgressView extends StatelessWidget {
  const UploadProgressView({
    super.key,
    required this.fileName,
    required this.progress,
  });

  final String fileName;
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
        Text(l10n.uploadTitle, style: textTheme.titleLarge),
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

class UploadSuccessView extends StatelessWidget {
  const UploadSuccessView({
    super.key,
    required this.file,
    required this.onAnother,
  });

  final StoredFile file;
  final VoidCallback onAnother;

  @override
  Widget build(BuildContext context) {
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
          l10n.uploadSuccessTitle,
          textAlign: TextAlign.center,
          style: textTheme.titleLarge,
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          l10n.uploadSuccessBody,
          textAlign: TextAlign.center,
          style: textTheme.bodyMedium?.copyWith(color: palette.mute),
        ),
        const SizedBox(height: AppSpacing.lg),
        Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: palette.bg,
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(color: palette.line),
          ),
          child: SelectableText(
            file.url,
            textAlign: TextAlign.center,
            style: textTheme.bodySmall?.copyWith(color: palette.ink),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        MButton(
          label: l10n.uploadCopyLink,
          icon: Icons.copy_rounded,
          onPressed: () async {
            await ClipboardShare.copy(file.url);
            if (!context.mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(l10n.uploadCopied)),
            );
          },
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            Expanded(
              child: MButton(
                label: l10n.uploadAnother,
                variant: MButtonVariant.ghost,
                onPressed: onAnother,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: MButton(
                label: l10n.uploadDone,
                variant: MButtonVariant.ghost,
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class UploadFailureView extends StatelessWidget {
  const UploadFailureView({
    super.key,
    required this.failure,
    required this.onRetry,
  });

  final Failure failure;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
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
        MButton(label: l10n.uploadRetry, onPressed: onRetry),
      ],
    );
  }
}
