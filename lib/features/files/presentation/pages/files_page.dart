import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:meong/design_system/tokens/colors.dart';
import 'package:meong/design_system/tokens/spacing.dart';
import 'package:meong/features/files/presentation/widgets/files_empty_state.dart';
import 'package:meong/features/files/presentation/widgets/files_filter_bar.dart';
import 'package:meong/features/upload/presentation/widgets/upload_sheet.dart';
import 'package:meong/l10n/generated/app_localizations.dart';

class FilesPage extends ConsumerWidget {
  const FilesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;

    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.page,
          AppSpacing.xxxl,
          AppSpacing.page,
          0,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _greeting(l10n),
                      style: textTheme.bodySmall?.copyWith(
                        color: palette.mute,
                      ),
                    ),
                    Text(l10n.appName, style: textTheme.displayLarge),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                  child: Text(
                    l10n.fileCount(0),
                    style: textTheme.bodySmall?.copyWith(color: palette.mute),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),
            const FilesFilterBar(),
            const SizedBox(height: AppSpacing.page),
            Expanded(
              child: FilesEmptyState(
                onUpload: () => showUploadSheet(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _greeting(AppLocalizations l10n) {
    final hour = DateTime.now().hour;
    if (hour < 11) return l10n.greetingMorning;
    if (hour < 15) return l10n.greetingAfternoon;
    if (hour < 18) return l10n.greetingEvening;
    return l10n.greetingNight;
  }
}
