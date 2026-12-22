import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:meong/app/di.dart';
import 'package:meong/core/error/failure.dart';
import 'package:meong/design_system/components/m_button.dart';
import 'package:meong/design_system/components/m_sheet.dart';
import 'package:meong/design_system/tokens/colors.dart';
import 'package:meong/design_system/tokens/spacing.dart';
import 'package:meong/features/albums/presentation/controllers/albums_controller.dart';
import 'package:meong/features/albums/presentation/widgets/album_form_parts.dart';
import 'package:meong/l10n/generated/app_localizations.dart';

Future<void> showImportAlbumSheet(BuildContext context) {
  return showMSheet<void>(
    context,
    builder: (_) => const ImportAlbumSheet(),
  );
}

class ImportAlbumSheet extends ConsumerStatefulWidget {
  const ImportAlbumSheet({super.key});

  @override
  ConsumerState<ImportAlbumSheet> createState() => _ImportAlbumSheetState();
}

class _ImportAlbumSheetState extends ConsumerState<ImportAlbumSheet> {
  final _url = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _url.dispose();
    super.dispose();
  }

  Future<void> _import() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final url = _url.text.trim();
    if (url.isEmpty) {
      setState(() => _error = l10n.errorInvalidUrl);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(albumsActionsProvider).importUrl(url);
      if (!mounted) return;
      ref.invalidate(albumsProvider);
      Navigator.of(context).pop();
      messenger.showSnackBar(SnackBar(content: Text(l10n.albumImported)));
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
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.albumImportTitle, style: textTheme.titleLarge),
        const SizedBox(height: AppSpacing.lg),
        AlbumField(controller: _url, hint: l10n.albumImportHint),
        if (_error != null) ...[
          const SizedBox(height: AppSpacing.sm),
          Text(
            _error!,
            style: textTheme.bodySmall?.copyWith(color: palette.coral),
          ),
        ],
        const SizedBox(height: AppSpacing.lg),
        MButton(
          label: _busy ? l10n.uploadPicking : l10n.albumImportAction,
          icon: Icons.link_rounded,
          onPressed: _busy ? null : _import,
        ),
      ],
    );
  }
}
