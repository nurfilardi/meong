import 'package:material_ui/material_ui.dart';
import 'package:meong/core/utils/url_utils.dart';
import 'package:meong/design_system/components/m_button.dart';
import 'package:meong/design_system/tokens/colors.dart';
import 'package:meong/design_system/tokens/radius.dart';
import 'package:meong/design_system/tokens/spacing.dart';
import 'package:meong/l10n/generated/app_localizations.dart';

/// Dialog input URL bersama untuk upload file dan impor album.
Future<String?> showUrlInputDialog(
  BuildContext context, {
  required String title,
  required String hint,
  required String submitLabel,
}) {
  return showDialog<String>(
    context: context,
    builder: (_) => _UrlInputDialog(
      title: title,
      hint: hint,
      submitLabel: submitLabel,
    ),
  );
}

class _UrlInputDialog extends StatefulWidget {
  const _UrlInputDialog({
    required this.title,
    required this.hint,
    required this.submitLabel,
  });

  final String title;
  final String hint;
  final String submitLabel;

  @override
  State<_UrlInputDialog> createState() => _UrlInputDialogState();
}

class _UrlInputDialogState extends State<_UrlInputDialog> {
  final _controller = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final value = _controller.text.trim();
    if (!UrlUtils.isValidHttpUrl(value)) {
      setState(() => _error = AppLocalizations.of(context).errorInvalidUrl);
      return;
    }
    Navigator.of(context).pop(value);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = context.palette;
    return AlertDialog(
      backgroundColor: palette.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.sheet),
      ),
      title: Text(widget.title),
      content: TextField(
        controller: _controller,
        autofocus: true,
        keyboardType: TextInputType.url,
        textInputAction: TextInputAction.done,
        onSubmitted: (_) => _submit(),
        style: Theme.of(context).textTheme.bodyMedium,
        decoration: InputDecoration(
          hintText: widget.hint,
          errorText: _error,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
        ),
      ),
      actionsPadding: const EdgeInsets.fromLTRB(
        AppSpacing.xl,
        0,
        AppSpacing.xl,
        AppSpacing.xl,
      ),
      actions: [
        MButton(
          label: l10n.uploadCancel,
          variant: MButtonVariant.ghost,
          expanded: false,
          onPressed: () => Navigator.of(context).pop(),
        ),
        MButton(
          label: widget.submitLabel,
          expanded: false,
          onPressed: _submit,
        ),
      ],
    );
  }
}
