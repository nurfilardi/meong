import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:material_ui/material_ui.dart';
import 'package:meong/app/di.dart';
import 'package:meong/core/database/stored_file.dart';
import 'package:meong/core/error/failure.dart';
import 'package:meong/core/utils/formatters.dart';
import 'package:meong/core/utils/greeting.dart';
import 'package:meong/design_system/components/file_tile.dart';
import 'package:meong/design_system/components/m_button.dart';
import 'package:meong/design_system/components/reveal.dart';
import 'package:meong/design_system/tokens/colors.dart';
import 'package:meong/design_system/tokens/spacing.dart';
import 'package:meong/features/files/presentation/widgets/file_detail_sheet.dart';
import 'package:meong/features/files/presentation/widgets/file_visual_kind.dart';
import 'package:meong/features/files/presentation/widgets/files_empty_state.dart';
import 'package:meong/features/upload/presentation/widgets/upload_sheet.dart';
import 'package:meong/l10n/generated/app_localizations.dart';

class FilesPage extends ConsumerWidget {
  const FilesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final filesAsync = ref.watch(accountFilesProvider);
    final files = filesAsync.value ?? const <StoredFile>[];
    final locale = Localizations.localeOf(context).toLanguageTag();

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
                      Greeting.forNow(l10n),
                      style: textTheme.bodySmall?.copyWith(color: palette.mute),
                    ),
                    Text(l10n.appName, style: textTheme.displayLarge),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                  child: Text(
                    l10n.fileCount(files.length),
                    style: textTheme.bodySmall?.copyWith(color: palette.mute),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.page),
            Expanded(
              child: filesAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, stack) => _FilesError(
                  message: error is Failure
                      ? error.message(l10n)
                      : l10n.errorUnknown,
                  onRetry: () => ref.invalidate(accountFilesProvider),
                ),
                data: (items) {
                  if (items.isEmpty) {
                    return FilesEmptyState(
                      onUpload: () => showUploadSheet(context),
                    );
                  }
                  return RefreshIndicator(
                    onRefresh: () async =>
                        ref.invalidate(accountFilesProvider),
                    child: MasonryGridView.count(
                      padding: const EdgeInsets.only(
                        bottom: AppSpacing.bottomClearance,
                      ),
                      crossAxisCount: 2,
                      mainAxisSpacing: AppSpacing.md,
                      crossAxisSpacing: AppSpacing.md,
                      itemCount: items.length,
                      itemBuilder: (context, index) {
                        final file = items[index];
                        return Reveal(
                          delay: Duration(milliseconds: (index.clamp(0, 8).toInt() * 45)),
                          child: FileTile(
                          url: file.url,
                          name: file.name,
                          sizeLabel: file.sizeBytes > 0
                              ? Formatters.bytes(file.sizeBytes, locale: locale)
                              : l10n.sizeUnknown,
                          kind: file.category.visualKind,
                          extension: file.extension,
                            onTap: () => showFileDetailSheet(context, file),
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilesError extends StatelessWidget {
  const _FilesError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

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
            Icon(Icons.cloud_off_rounded, size: 36, color: palette.mute),
            const SizedBox(height: AppSpacing.md),
            Text(
              message,
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium?.copyWith(color: palette.mute),
            ),
            const SizedBox(height: AppSpacing.lg),
            SizedBox(
              width: 160,
              child: MButton(label: l10n.retry, onPressed: onRetry),
            ),
          ],
        ),
      ),
    );
  }
}
