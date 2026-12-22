import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:meong/app/di.dart';
import 'package:meong/core/config/constants.dart';
import 'package:meong/design_system/tokens/colors.dart';
import 'package:meong/design_system/tokens/radius.dart';
import 'package:meong/design_system/tokens/spacing.dart';
import 'package:meong/features/settings/presentation/widgets/settings_card.dart';
import 'package:meong/l10n/generated/app_localizations.dart';

/// Kartu tentang aplikasi, pengembang, tautan, dan lisensi.
class AboutCard extends ConsumerWidget {
  const AboutCard({super.key});

  Future<void> _open(BuildContext context, WidgetRef ref, String url) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context);
    final opened = await ref.read(settingsActionsProvider).openLink(url);
    if (!opened && context.mounted) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.aboutOpenFailed)));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final info = ref.watch(appInfoProvider).value;

    return SettingsCard(
      title: l10n.aboutTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: palette.butter,
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: Icon(
                  Icons.pets_rounded,
                  color: palette.ink,
                  size: 26,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.appName, style: textTheme.titleLarge),
                    Text(
                      l10n.tagline,
                      style: textTheme.bodySmall?.copyWith(
                        color: palette.mute,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          if (info != null) ...[
            _AboutInfo(
              label: l10n.aboutVersion(
                info.version,
                info.buildNumber.isEmpty ? '-' : info.buildNumber,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            _AboutInfo(label: l10n.aboutPackage(info.packageName)),
            const SizedBox(height: AppSpacing.md),
          ],
          _AboutInfo(label: l10n.aboutDeveloper, value: l10n.aboutDeveloperName),
          const SizedBox(height: AppSpacing.md),
          Container(height: 1, color: palette.line),
          const SizedBox(height: AppSpacing.sm),
          _AboutLink(
            icon: Icons.code_rounded,
            label: l10n.aboutRepository,
            onTap: () => _open(context, ref, AppConstants.repoUrl),
          ),
          _AboutLink(
            icon: Icons.favorite_outline_rounded,
            label: l10n.aboutDonate,
            onTap: () => _open(context, ref, AppConstants.donateUrl),
          ),
          _AboutLink(
            icon: Icons.send_rounded,
            label: l10n.aboutTelegram,
            onTap: () => _open(context, ref, AppConstants.telegramUrl),
          ),
          const SizedBox(height: AppSpacing.sm),
          Container(height: 1, color: palette.line),
          const SizedBox(height: AppSpacing.sm),
          Text(
            l10n.aboutLicense,
            style: textTheme.bodySmall?.copyWith(color: palette.mute),
          ),
        ],
      ),
    );
  }
}

class _AboutInfo extends StatelessWidget {
  const _AboutInfo({required this.label, this.value});

  final String label;
  final String? value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final palette = context.palette;
    if (value == null) {
      return Text(
        label,
        style: textTheme.bodySmall?.copyWith(color: palette.mute),
      );
    }
    return Row(
      children: [
        Text(
          label,
          style: textTheme.bodySmall?.copyWith(color: palette.mute),
        ),
        const Spacer(),
        Text(value!, style: textTheme.bodySmall),
      ],
    );
  }
}

class _AboutLink extends StatelessWidget {
  const _AboutLink({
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
        borderRadius: BorderRadius.circular(AppRadius.sm),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
            child: Row(
              children: [
                Icon(icon, size: 20, color: palette.accent),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    label,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  size: 20,
                  color: palette.mute,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
