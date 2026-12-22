import 'package:material_ui/material_ui.dart';
import 'package:meong/design_system/components/m_button.dart';
import 'package:meong/design_system/tokens/colors.dart';
import 'package:meong/design_system/tokens/spacing.dart';
import 'package:meong/l10n/generated/app_localizations.dart';

class FilesEmptyState extends StatelessWidget {
  const FilesEmptyState({super.key, required this.onUpload});

  final VoidCallback onUpload;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.bottomClearance),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                color: palette.butter.withValues(alpha: 0.55),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.video_library_outlined,
                size: 44,
                color: palette.ink,
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            Text(l10n.filesEmptyTitle, style: textTheme.titleLarge),
            const SizedBox(height: AppSpacing.sm),
            Text(
              l10n.filesEmptyBody,
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium?.copyWith(color: palette.mute),
            ),
            const SizedBox(height: AppSpacing.xl),
            SizedBox(
              width: 190,
              child: MButton(
                label: l10n.uploadAction,
                icon: Icons.add_rounded,
                onPressed: onUpload,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
