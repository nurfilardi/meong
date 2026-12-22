import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:meong/core/database/stored_file.dart';
import 'package:meong/core/error/failure.dart';
import 'package:meong/core/utils/file_category.dart';
import 'package:meong/core/utils/formatters.dart';
import 'package:meong/design_system/components/file_tile.dart';
import 'package:meong/design_system/components/m_button.dart';
import 'package:meong/design_system/tokens/colors.dart';
import 'package:meong/design_system/tokens/spacing.dart';
import 'package:meong/features/files/presentation/controllers/files_controller.dart';
import 'package:meong/features/files/presentation/controllers/files_filter_controller.dart';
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
    final filter = ref.watch(fileFilterProvider);
    final filesAsync = ref.watch(filesHistoryProvider);
    final files = filesAsync.valueOrNull ?? const <StoredFile>[];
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
                      _greeting(l10n),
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
            const SizedBox(height: AppSpacing.xl),
            const FilesFilterBar(),
            const SizedBox(height: AppSpacing.page),
            Expanded(
              child: filesAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, stack) => _FilesError(
                  message: error is Failure
                      ? error.message(l10n)
                      : l10n.errorUnknown,
                  onRetry: () => ref.invalidate(filesHistoryProvider),
                ),
                data: (all) {
                  if (all.isEmpty) {
                    return FilesEmptyState(
                      onUpload: () => showUploadSheet(context),
                    );
                  }
                  final visible = _applyFilter(all, filter);
                  if (visible.isEmpty) {
                    return _NoMatch(label: l10n.filesNoMatch);
                  }
                  return GridView.builder(
                    padding: const EdgeInsets.only(
                      bottom: AppSpacing.bottomClearance,
                    ),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: AppSpacing.md,
                          crossAxisSpacing: AppSpacing.md,
                          childAspectRatio: 0.86,
                        ),
                    itemCount: visible.length,
                    itemBuilder: (context, index) {
                      final file = visible[index];
                      return FileTile(
                        name: file.name,
                        sizeLabel: file.sizeBytes > 0
                            ? Formatters.bytes(file.sizeBytes, locale: locale)
                            : l10n.sizeUnknown,
                        kind: _visualKind(file.category),
                        extension: file.extension,
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<StoredFile> _applyFilter(List<StoredFile> files, FileFilter filter) {
    return switch (filter) {
      FileFilter.all => files,
      FileFilter.image => files
          .where((file) => file.category == FileCategory.image)
          .toList(growable: false),
      FileFilter.video => files
          .where((file) => file.category == FileCategory.video)
          .toList(growable: false),
      FileFilter.other => files
          .where(
            (file) =>
                file.category == FileCategory.audio ||
                file.category == FileCategory.other,
          )
          .toList(growable: false),
    };
  }

  FileVisualKind _visualKind(FileCategory category) {
    return switch (category) {
      FileCategory.image => FileVisualKind.image,
      FileCategory.video => FileVisualKind.video,
      FileCategory.audio => FileVisualKind.audio,
      FileCategory.other => FileVisualKind.other,
    };
  }

  String _greeting(AppLocalizations l10n) {
    final hour = DateTime.now().hour;
    if (hour < 11) return l10n.greetingMorning;
    if (hour < 15) return l10n.greetingAfternoon;
    if (hour < 18) return l10n.greetingEvening;
    return l10n.greetingNight;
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

class _NoMatch extends StatelessWidget {
  const _NoMatch({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Center(
      child: Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.bottomClearance),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: palette.mute,
          ),
        ),
      ),
    );
  }
}
