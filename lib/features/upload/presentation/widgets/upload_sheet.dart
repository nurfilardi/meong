import 'package:material_ui/material_ui.dart';
import 'package:meong/design_system/components/m_sheet.dart';
import 'package:meong/design_system/tokens/colors.dart';
import 'package:meong/design_system/tokens/radius.dart';
import 'package:meong/design_system/tokens/spacing.dart';
import 'package:meong/design_system/tokens/typography.dart';
import 'package:meong/l10n/generated/app_localizations.dart';

Future<void> showUploadSheet(BuildContext context) {
  return showMSheet<void>(
    context,
    builder: (sheetContext) => const UploadSheet(),
  );
}

/// Isi bottom sheet upload. Aksi sumber diisi pada tahap upload.
class UploadSheet extends StatelessWidget {
  const UploadSheet({super.key});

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
        const SizedBox(height: AppSpacing.xs),
        Text(
          l10n.uploadPickSource,
          style: textTheme.bodyMedium?.copyWith(color: palette.mute),
        ),
        const SizedBox(height: AppSpacing.xl),
        Row(
          children: [
            Expanded(
              child: _SourceButton(
                icon: Icons.photo_library_outlined,
                label: l10n.uploadGallery,
                onTap: () => Navigator.of(context).pop(),
              ),
            ),
            const SizedBox(width: AppSpacing.smd),
            Expanded(
              child: _SourceButton(
                icon: Icons.insert_drive_file_outlined,
                label: l10n.uploadFile,
                onTap: () => Navigator.of(context).pop(),
              ),
            ),
            const SizedBox(width: AppSpacing.smd),
            Expanded(
              child: _SourceButton(
                icon: Icons.link_rounded,
                label: l10n.uploadUrl,
                onTap: () => Navigator.of(context).pop(),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _SourceButton extends StatelessWidget {
  const _SourceButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Semantics(
      button: true,
      label: label,
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(AppRadius.tile),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.page),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadius.tile),
              border: Border.all(color: palette.line),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 24, color: palette.ink),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.labelMedium.copyWith(
                    color: palette.ink,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
