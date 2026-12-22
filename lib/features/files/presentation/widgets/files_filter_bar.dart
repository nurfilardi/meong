import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:meong/design_system/components/m_chip.dart';
import 'package:meong/design_system/tokens/spacing.dart';
import 'package:meong/features/files/presentation/controllers/files_filter_controller.dart';
import 'package:meong/l10n/generated/app_localizations.dart';

class FilesFilterBar extends ConsumerWidget {
  const FilesFilterBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final selected = ref.watch(fileFilterProvider);
    final entries = <(FileFilter, String)>[
      (FileFilter.all, l10n.filterAll),
      (FileFilter.image, l10n.filterPhotos),
      (FileFilter.video, l10n.filterVideos),
      (FileFilter.other, l10n.filterOther),
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (var i = 0; i < entries.length; i++) ...[
            MChip(
              label: entries[i].$2,
              selected: selected == entries[i].$1,
              onTap: () =>
                  ref.read(fileFilterProvider.notifier).select(entries[i].$1),
            ),
            if (i != entries.length - 1) const SizedBox(width: AppSpacing.sm),
          ],
        ],
      ),
    );
  }
}
