import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:meong/app/di.dart';
import 'package:meong/core/error/failure.dart';
import 'package:meong/design_system/components/m_button.dart';
import 'package:meong/design_system/components/m_confirm_dialog.dart';
import 'package:meong/design_system/tokens/colors.dart';
import 'package:meong/design_system/tokens/radius.dart';
import 'package:meong/design_system/tokens/spacing.dart';
import 'package:meong/features/settings/presentation/widgets/settings_card.dart';
import 'package:meong/l10n/generated/app_localizations.dart';

/// Kartu akun catbox: menampilkan username dan tombol keluar.
class AccountCard extends ConsumerWidget {
  const AccountCard({super.key});

  Future<void> _logout(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showMConfirmDialog(
      context,
      title: l10n.settingsLogoutTitle,
      body: l10n.settingsLogoutBody,
      confirmLabel: l10n.settingsLogout,
      cancelLabel: l10n.uploadCancel,
    );
    if (!confirmed) return;
    try {
      await ref.read(authRepositoryProvider).logout();
      ref.invalidate(authSessionProvider);
      ref.invalidate(userhashProvider);
    } on Failure catch (failure) {
      messenger.showSnackBar(
        SnackBar(content: Text(failure.message(l10n))),
      );
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.errorUnknown)));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final username =
        ref.watch(authSessionProvider).value?.username ?? '-';

    return SettingsCard(
      title: l10n.settingsAccountTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: palette.butter,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.person_rounded,
                  color: palette.ink,
                  size: 24,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(username, style: textTheme.titleMedium),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      l10n.settingsConnected(username),
                      style: textTheme.bodySmall?.copyWith(
                        color: palette.mute,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          MButton(
            label: l10n.settingsLogout,
            icon: Icons.logout_rounded,
            variant: MButtonVariant.ghost,
            onPressed: () => _logout(context, ref),
          ),
        ],
      ),
    );
  }
}
