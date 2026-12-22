import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:meong/app/di.dart';
import 'package:meong/core/error/failure.dart';
import 'package:meong/design_system/components/m_button.dart';
import 'package:meong/design_system/tokens/colors.dart';
import 'package:meong/design_system/tokens/spacing.dart';
import 'package:meong/features/settings/presentation/widgets/settings_card.dart';
import 'package:meong/l10n/generated/app_localizations.dart';

/// Kartu cadangan: ekspor dan impor riwayat JSON.
class BackupCard extends ConsumerStatefulWidget {
  const BackupCard({super.key});

  @override
  ConsumerState<BackupCard> createState() => _BackupCardState();
}

class _BackupCardState extends ConsumerState<BackupCard> {
  bool _busy = false;
  String? _error;

  Future<void> _run(Future<String?> Function() action) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final message = await action();
      if (!mounted) return;
      setState(() => _busy = false);
      if (message != null) {
        messenger.showSnackBar(SnackBar(content: Text(message)));
      }
    } on Failure catch (failure) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = failure.message(l10n);
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = l10n.errorUnknown;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;

    return SettingsCard(
      title: l10n.settingsBackupTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.settingsBackupBody,
            style: textTheme.bodyMedium?.copyWith(color: palette.mute),
          ),
          if (_error != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              _error!,
              style: textTheme.bodySmall?.copyWith(color: palette.coral),
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: MButton(
                  label: l10n.settingsExport,
                  icon: Icons.file_upload_outlined,
                  variant: MButtonVariant.ghost,
                  onPressed: _busy
                      ? null
                      : () => _run(() async {
                          final saved = await ref
                              .read(settingsActionsProvider)
                              .exportBackup();
                          return saved ? l10n.settingsExportDone : null;
                        }),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: MButton(
                  label: l10n.settingsImport,
                  icon: Icons.file_download_outlined,
                  variant: MButtonVariant.ghost,
                  onPressed: _busy
                      ? null
                      : () => _run(() async {
                          final count = await ref
                              .read(settingsActionsProvider)
                              .importBackup();
                          if (count == null) return null;
                          return l10n.settingsImportDone(count);
                        }),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
