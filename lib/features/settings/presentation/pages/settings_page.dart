import 'package:material_ui/material_ui.dart';
import 'package:meong/design_system/components/reveal.dart';
import 'package:meong/design_system/tokens/spacing.dart';
import 'package:meong/features/settings/presentation/pages/about_settings_page.dart';
import 'package:meong/features/settings/presentation/pages/account_settings_page.dart';
import 'package:meong/features/settings/presentation/pages/appearance_settings_page.dart';
import 'package:meong/features/settings/presentation/pages/backup_settings_page.dart';
import 'package:meong/features/settings/presentation/widgets/settings_category_tile.dart';
import 'package:meong/l10n/generated/app_localizations.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  void _open(BuildContext context, Widget page) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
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
          Reveal(
            child: SettingsCategoryTile(
              icon: Icons.person_rounded,
              title: l10n.settingsAccountTitle,
              subtitle: l10n.settingsAccountSubtitle,
              onTap: () => _open(context, const AccountSettingsPage()),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Reveal(
            delay: const Duration(milliseconds: 60),
            child: SettingsCategoryTile(
              icon: Icons.palette_outlined,
              title: l10n.settingsAppearance,
              subtitle: l10n.settingsAppearanceSubtitle,
              onTap: () => _open(context, const AppearanceSettingsPage()),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Reveal(
            delay: const Duration(milliseconds: 120),
            child: SettingsCategoryTile(
              icon: Icons.backup_outlined,
              title: l10n.settingsBackupTitle,
              subtitle: l10n.settingsBackupSubtitle,
              onTap: () => _open(context, const BackupSettingsPage()),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Reveal(
            delay: const Duration(milliseconds: 180),
            child: SettingsCategoryTile(
              icon: Icons.info_outline_rounded,
              title: l10n.aboutTitle,
              subtitle: l10n.aboutSubtitle,
              onTap: () => _open(context, const AboutSettingsPage()),
            ),
          ),
        ],
      ),
    );
  }
}
