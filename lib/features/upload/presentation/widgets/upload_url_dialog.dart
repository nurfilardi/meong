import 'package:material_ui/material_ui.dart';
import 'package:meong/core/utils/url_utils.dart';
import 'package:meong/design_system/components/m_button.dart';
import 'package:meong/design_system/tokens/colors.dart';
import 'package:meong/design_system/tokens/radius.dart';
import 'package:meong/design_system/tokens/spacing.dart';
import 'package:meong/l10n/generated/app_localizations.dart';

Future<String?> showUploadUrlDialog(BuildContext context) {
  return showDialog<String>(
    context: context,
    builder: (_) => const UploadUrlDialog(),
  );
}

class UploadUrlDialog extends StatefulWidget {
  const UploadUrlDialog({super.key});

  @override
  State<UploadUrlDialog> createState() => _UploadUrlDialogState();
}

class _UploadUrlDialogState extends State<UploadUrlDialog> {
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
      title: Text(l10n.uploadUrlTitle),
      content: TextField(
        controller: _controller,
        autofocus: true,
        keyboardType: TextInputType.url,
        textInputAction: TextInputAction.done,
        onSubmitted: (_) => _submit(),
        style: Theme.of(context).textTheme.bodyMedium,
        decoration: InputDecoration(
          hintText: l10n.uploadUrlHint,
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
          label: l10n.uploadStart,
          expanded: false,
          onPressed: _submit,
        ),
      ],
    );
  }
}
