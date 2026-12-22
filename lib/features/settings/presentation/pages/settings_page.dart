import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:meong/design_system/tokens/spacing.dart';
import 'package:meong/features/settings/presentation/widgets/about_card.dart';
import 'package:meong/features/settings/presentation/widgets/appearance_card.dart';
import 'package:meong/features/settings/presentation/widgets/backup_card.dart';
import 'package:meong/features/settings/presentation/widgets/userhash_card.dart';
import 'package:meong/l10n/generated/app_localizations.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.page,
          AppSpacing.xxxl,
          AppSpacing.page,
          AppSpacing.viewBottomInset,
        ),
        children: [
          Text(
            l10n.settingsTitle,
            style: Theme.of(context).textTheme.displayLarge,
          ),
          const SizedBox(height: AppSpacing.xl),
          const AppearanceCard(),
          const SizedBox(height: AppSpacing.xl),
          const UserhashCard(),
          const SizedBox(height: AppSpacing.xl),
          const BackupCard(),
          const SizedBox(height: AppSpacing.xl),
          const AboutCard(),
        ],
      ),
    );
  }
}
