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

/// Kartu userhash catbox: simpan, lihat/sembunyikan, dan hapus.
class UserhashCard extends ConsumerStatefulWidget {
  const UserhashCard({super.key});

  @override
  ConsumerState<UserhashCard> createState() => _UserhashCardState();
}

class _UserhashCardState extends ConsumerState<UserhashCard> {
  final _controller = TextEditingController();
  bool _initialized = false;
  bool _edited = false;
  bool _obscure = true;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final value = _controller.text.trim();
    if (value.isEmpty) {
      setState(() => _error = l10n.settingsUserhashEmpty);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(settingsActionsProvider).saveUserhash(value);
      if (!mounted) return;
      ref.invalidate(userhashProvider);
      _controller.text = value;
      setState(() {
        _busy = false;
        _edited = false;
        _initialized = true;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.settingsUserhashSaved)),
      );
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

  Future<void> _clear() async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showMConfirmDialog(
      context,
      title: l10n.settingsUserhashClearTitle,
      body: l10n.settingsUserhashClearBody,
      confirmLabel: l10n.settingsUserhashClear,
      cancelLabel: l10n.uploadCancel,
    );
    if (!confirmed || !mounted) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(settingsActionsProvider).clearUserhash();
      if (!mounted) return;
      ref.invalidate(userhashProvider);
      _controller.clear();
      setState(() {
        _busy = false;
        _edited = false;
        _initialized = true;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.settingsUserhashCleared)),
      );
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
    final stored = ref.watch(userhashProvider);

    stored.whenData((value) {
      if (!_initialized && !_edited) {
        _controller.text = value ?? '';
        _initialized = true;
      }
    });

    return SettingsCard(
      title: l10n.settingsUserhashTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _controller,
            enabled: !_busy,
            obscureText: _obscure,
            autocorrect: false,
            enableSuggestions: false,
            onChanged: (_) {
              _edited = true;
              if (_error != null) setState(() => _error = null);
            },
            decoration: InputDecoration(
              hintText: l10n.settingsUserhashHint,
              filled: true,
              fillColor: palette.bg,
              suffixIcon: IconButton(
                onPressed: () => setState(() => _obscure = !_obscure),
                icon: Icon(
                  _obscure
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  color: palette.mute,
                ),
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppRadius.md),
                borderSide: BorderSide(color: palette.line),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppRadius.md),
                borderSide: BorderSide(color: palette.line),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppRadius.md),
                borderSide: BorderSide(color: palette.accent),
              ),
            ),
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
                  label: l10n.settingsUserhashSave,
                  onPressed: _busy ? null : _save,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              MButton(
                label: l10n.settingsUserhashClear,
                variant: MButtonVariant.ghost,
                expanded: false,
                onPressed: _busy ? null : _clear,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
