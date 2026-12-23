import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:meong/app/di.dart';
import 'package:meong/design_system/components/m_button.dart';
import 'package:meong/design_system/components/m_sheet.dart';
import 'package:meong/design_system/tokens/colors.dart';
import 'package:meong/design_system/tokens/spacing.dart';
import 'package:meong/l10n/generated/app_localizations.dart';

Future<String?> showOnboardingFeedSheet(BuildContext context) {
  return showMSheet<String>(
    context,
    builder: (_) => const OnboardingFeedSheet(),
  );
}

class OnboardingFeedSheet extends ConsumerStatefulWidget {
  const OnboardingFeedSheet({super.key});

  @override
  ConsumerState<OnboardingFeedSheet> createState() => _OnboardingFeedSheetState();
}

class _OnboardingFeedSheetState extends ConsumerState<OnboardingFeedSheet> {
  bool _busy = false;
  String? _error;

  Future<void> _pick() async {
    final l10n = AppLocalizations.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final name = await ref.read(onboardingPickerProvider).pickFileName();
      if (!mounted) return;
      if (name == null) {
        setState(() => _busy = false);
        return;
      }
      Navigator.of(context).pop(name);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = l10n.errorFileReadFailed;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.onboardingFeedTitle, style: textTheme.titleLarge),
        const SizedBox(height: AppSpacing.xs),
        Text(
          l10n.onboardingFeedBody,
          style: textTheme.bodyMedium?.copyWith(color: palette.mute),
        ),
        if (_error != null) ...[
          const SizedBox(height: AppSpacing.sm),
          Text(
            _error!,
            style: textTheme.bodySmall?.copyWith(color: palette.coral),
          ),
        ],
        const SizedBox(height: AppSpacing.xl),
        MButton(
          label: _busy ? l10n.uploadPicking : l10n.onboardingPickFile,
          icon: Icons.attach_file_rounded,
          onPressed: _busy ? null : _pick,
        ),
      ],
    );
  }
}
