import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:meong/app/di.dart';
import 'package:meong/core/database/album.dart';
import 'package:meong/core/error/failure.dart';
import 'package:meong/core/utils/clipboard_share.dart';
import 'package:meong/core/utils/formatters.dart';
import 'package:meong/design_system/components/m_button.dart';
import 'package:meong/design_system/components/m_confirm_dialog.dart';
import 'package:meong/design_system/components/m_sheet.dart';
import 'package:meong/design_system/tokens/colors.dart';
import 'package:meong/design_system/tokens/spacing.dart';
import 'package:meong/l10n/generated/app_localizations.dart';

Future<void> showAlbumDetailSheet(BuildContext context, Album album) {
  return showMSheet<void>(
    context,
    builder: (_) => AlbumDetailSheet(album: album),
  );
}

class AlbumDetailSheet extends ConsumerStatefulWidget {
  const AlbumDetailSheet({super.key, required this.album});

  final Album album;

  @override
  ConsumerState<AlbumDetailSheet> createState() => _AlbumDetailSheetState();
}

class _AlbumDetailSheetState extends ConsumerState<AlbumDetailSheet> {
  bool _busy = false;
  String? _error;

  Future<void> _copy() async {
    final l10n = AppLocalizations.of(context);
    final url = widget.album.url;
    if (url == null) return;
    await ClipboardShare.copy(url);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.detailCopied)),
    );
  }

  Future<void> _share() async {
    final l10n = AppLocalizations.of(context);
    final url = widget.album.url;
    if (url == null) return;
    final box = context.findRenderObject() as RenderBox?;
    final origin = box == null
        ? null
        : box.localToGlobal(Offset.zero) & box.size;
    try {
      await ClipboardShare.share(
        url,
        subject: widget.album.title,
        origin: origin,
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = l10n.errorUnknown);
    }
  }

  Future<void> _remove() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showMConfirmDialog(
      context,
      title: l10n.albumRemoveTitle,
      body: l10n.albumRemoveBody,
      confirmLabel: l10n.albumRemoveLocal,
      cancelLabel: l10n.uploadCancel,
    );
    if (!confirmed || !mounted) return;

    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(albumsActionsProvider).removeLocal(widget.album.id);
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.albumRemoved)),
      );
      Navigator.of(context).pop();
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
    final locale = Localizations.localeOf(context).toLanguageTag();
    final album = widget.album;
    final url = album.url;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(album.title, style: textTheme.titleLarge),
          if (album.description.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              album.description,
              style: textTheme.bodyMedium?.copyWith(color: palette.mute),
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Text(
                l10n.fileCount(album.fileCount),
                style: textTheme.bodySmall?.copyWith(color: palette.mute),
              ),
              const SizedBox(width: AppSpacing.sm),
              Text(
                Formatters.date(album.createdAt, locale: locale),
                style: textTheme.bodySmall?.copyWith(color: palette.mute),
              ),
            ],
          ),
          if (url != null) ...[
            const SizedBox(height: AppSpacing.md),
            SelectableText(
              url,
              style: textTheme.bodySmall?.copyWith(color: palette.ink),
            ),
          ],
          if (_error != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              _error!,
              style: textTheme.bodySmall?.copyWith(color: palette.coral),
            ),
          ],
          const SizedBox(height: AppSpacing.xl),
          if (url != null) ...[
            MButton(
              label: l10n.uploadCopyLink,
              icon: Icons.copy_rounded,
              onPressed: _busy ? null : _copy,
            ),
            const SizedBox(height: AppSpacing.sm),
            MButton(
              label: l10n.detailShare,
              icon: Icons.share_rounded,
              variant: MButtonVariant.ghost,
              onPressed: _busy ? null : _share,
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
          MButton(
            label: l10n.albumRemoveLocal,
            icon: Icons.delete_outline_rounded,
            variant: MButtonVariant.danger,
            onPressed: _busy ? null : _remove,
          ),
        ],
      ),
    );
  }
}
