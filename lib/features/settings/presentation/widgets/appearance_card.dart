import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:meong/app/app_navigator.dart';
import 'package:meong/app/di.dart';
import 'package:meong/design_system/components/m_button.dart';
import 'package:meong/design_system/components/language_selector.dart';
import 'package:meong/design_system/components/m_chip.dart';
import 'package:meong/design_system/tokens/colors.dart';
import 'package:meong/design_system/tokens/spacing.dart';
import 'package:meong/features/settings/presentation/widgets/settings_card.dart';
import 'package:meong/l10n/generated/app_localizations.dart';

/// Kartu tampilan: tema, bisu suara, putar ulang sambutan, metadata foto.
class AppearanceCard extends ConsumerWidget {
  const AppearanceCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final themeMode = ref.watch(themeModeProvider);
    final muted = ref.watch(muteProvider);

    return SettingsCard(
      title: l10n.settingsAppearance,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              MChip(
                label: l10n.settingsThemeSystem,
                selected: themeMode == ThemeMode.system,
                onTap: () => ref
                    .read(themeModeProvider.notifier)
                    .setMode(ThemeMode.system),
              ),
              MChip(
                label: l10n.settingsThemeLight,
                selected: themeMode == ThemeMode.light,
                onTap: () => ref
                    .read(themeModeProvider.notifier)
                    .setMode(ThemeMode.light),
              ),
              MChip(
                label: l10n.settingsThemeDark,
                selected: themeMode == ThemeMode.dark,
                onTap: () => ref
                    .read(themeModeProvider.notifier)
                    .setMode(ThemeMode.dark),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(l10n.settingsLanguage, style: textTheme.labelMedium),
          const SizedBox(height: AppSpacing.sm),
          LanguageSelector(
            languageCode: Localizations.localeOf(context).languageCode,
            onSelected: (code) =>
                ref.read(localeProvider.notifier).setLocale(code),
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            children: [
              Expanded(
                child: Text(l10n.settingsMute, style: textTheme.bodyLarge),
              ),
              Switch(
                value: muted,
                onChanged: (value) =>
                    ref.read(muteProvider.notifier).setMuted(value),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.settingsPhotoMeta,
                  style: textTheme.bodyLarge,
                ),
              ),
              Text(
                l10n.settingsActive,
                style: textTheme.bodySmall?.copyWith(color: palette.mute),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          MButton(
            label: l10n.settingsReplay,
            icon: Icons.replay_rounded,
            variant: MButtonVariant.ghost,
            onPressed: () => openOnboardingReplay(context),
          ),
        ],
      ),
    );
  }
}
