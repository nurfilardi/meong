import 'package:material_ui/material_ui.dart';
import 'package:meong/core/database/stored_file.dart';
import 'package:meong/core/utils/formatters.dart';
import 'package:meong/design_system/components/m_button.dart';
import 'package:meong/design_system/tokens/colors.dart';
import 'package:meong/design_system/tokens/radius.dart';
import 'package:meong/design_system/tokens/spacing.dart';
import 'package:meong/features/files/presentation/widgets/file_detail_preview.dart';
import 'package:meong/l10n/generated/app_localizations.dart';

/// Isi bottom sheet detail file: preview, metadata, salin, bagikan, hapus.
class FileDetailBody extends StatelessWidget {
  const FileDetailBody({
    super.key,
    required this.file,
    required this.copied,
    required this.busy,
    required this.downloading,
    required this.error,
    required this.onCopy,
    required this.onShare,
    required this.onDownload,
    required this.onDelete,
    this.duration,
    this.onDuration,
  });

  final StoredFile file;
  final bool copied;
  final bool busy;
  final bool downloading;
  final String? error;
  final VoidCallback onCopy;
  final VoidCallback onShare;
  final VoidCallback onDownload;
  final VoidCallback onDelete;
  final Duration? duration;
  final ValueChanged<Duration>? onDuration;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final size = file.sizeBytes > 0
        ? Formatters.bytes(file.sizeBytes, locale: locale)
        : l10n.sizeUnknown;
    final date = Formatters.date(file.createdAt, locale: locale);
    final extension = file.extension?.toUpperCase();

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FileDetailPreview(file: file, onDuration: onDuration),
        const SizedBox(height: AppSpacing.lg),
        Text(
          file.name,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: textTheme.titleLarge,
        ),
        const SizedBox(height: AppSpacing.sm),
        SelectableText(
          file.url,
          style: textTheme.bodySmall?.copyWith(color: palette.mute),
        ),
        const SizedBox(height: AppSpacing.md),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            _MetaPill(label: size),
            _MetaPill(label: date),
            if (extension != null && extension.isNotEmpty)
              _MetaPill(label: extension),
            if (duration != null && duration!.inMilliseconds > 0)
              _MetaPill(label: Formatters.duration(duration!)),
          ],
        ),
        if (error != null) ...[
          const SizedBox(height: AppSpacing.md),
          Semantics(
            liveRegion: true,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.error_outline_rounded,
                  size: 18,
                  color: palette.coral,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    error!,
                    style: textTheme.bodySmall?.copyWith(color: palette.coral),
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.xl),
        MButton(
          label: downloading ? l10n.detailDownloading : l10n.detailDownload,
          icon: Icons.download_rounded,
          onPressed: (busy || downloading) ? null : onDownload,
        ),
        const SizedBox(height: AppSpacing.sm),
        MButton(
          label: copied ? l10n.detailCopied : l10n.uploadCopyLink,
          icon: copied ? Icons.check_rounded : Icons.copy_rounded,
          variant: MButtonVariant.ghost,
          onPressed: busy ? null : onCopy,
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            Expanded(
              child: MButton(
                label: l10n.detailShare,
                icon: Icons.share_rounded,
                variant: MButtonVariant.ghost,
                onPressed: busy ? null : onShare,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: MButton(
                label: busy ? l10n.detailDeleting : l10n.detailDelete,
                icon: Icons.delete_outline_rounded,
                variant: MButtonVariant.danger,
                onPressed: busy ? null : onDelete,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _MetaPill extends StatelessWidget {
  const _MetaPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: palette.bg,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(color: palette.line),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          color: palette.ink,
        ),
      ),
    );
  }
}
