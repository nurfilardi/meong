import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:meong/app/di.dart';
import 'package:meong/core/database/stored_file.dart';
import 'package:meong/core/error/failure.dart';
import 'package:meong/core/utils/clipboard_share.dart';
import 'package:meong/design_system/components/m_confirm_dialog.dart';
import 'package:meong/design_system/components/m_sheet.dart';
import 'package:meong/features/files/domain/delete_outcome.dart';
import 'package:meong/features/files/presentation/widgets/file_detail_body.dart';
import 'package:meong/l10n/generated/app_localizations.dart';

Future<void> showFileDetailSheet(BuildContext context, StoredFile file) {
  return showMSheet<void>(
    context,
    builder: (sheetContext) => FileDetailSheet(file: file),
  );
}

class FileDetailSheet extends ConsumerStatefulWidget {
  const FileDetailSheet({super.key, required this.file});

  final StoredFile file;

  @override
  ConsumerState<FileDetailSheet> createState() => _FileDetailSheetState();
}

class _FileDetailSheetState extends ConsumerState<FileDetailSheet> {
  bool _copied = false;
  bool _busy = false;
  bool _downloading = false;
  Duration? _duration;
  String? _error;
  Timer? _copiedTimer;

  @override
  void dispose() {
    _copiedTimer?.cancel();
    super.dispose();
  }

  Future<void> _copy() async {
    await ClipboardShare.copy(widget.file.url);
    if (!mounted) return;
    setState(() {
      _copied = true;
      _error = null;
    });
    _copiedTimer?.cancel();
    _copiedTimer = Timer(const Duration(milliseconds: 1500), () {
      if (mounted) setState(() => _copied = false);
    });
  }

  Future<void> _share() async {
    final l10n = AppLocalizations.of(context);
    final box = context.findRenderObject() as RenderBox?;
    final origin = box == null
        ? null
        : box.localToGlobal(Offset.zero) & box.size;
    try {
      await ClipboardShare.share(
        widget.file.url,
        subject: widget.file.name,
        origin: origin,
      );
      if (mounted) setState(() => _error = null);
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = l10n.errorUnknown);
    }
  }

  Future<void> _download() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final actions = ref.read(filesActionsProvider);
    setState(() {
      _downloading = true;
      _error = null;
    });
    try {
      final saved = await actions.download(widget.file);
      if (!mounted) return;
      setState(() => _downloading = false);
      if (saved) {
        messenger.showSnackBar(
          SnackBar(content: Text(l10n.detailDownloaded)),
        );
      }
    } on Failure catch (failure) {
      if (!mounted) return;
      setState(() {
        _downloading = false;
        _error = failure.message(l10n);
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _downloading = false;
        _error = l10n.errorUnknown;
      });
    }
  }

  Future<void> _delete() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final actions = ref.read(filesActionsProvider);

    final bool remote;
    try {
      remote = await actions.canDeleteRemote();
    } on Failure catch (failure) {
      if (!mounted) return;
      setState(() => _error = failure.message(l10n));
      return;
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = l10n.errorUnknown);
      return;
    }
    if (!mounted) return;

    final confirmed = await showMConfirmDialog(
      context,
      title: remote ? l10n.detailDeleteTitle : l10n.detailDeleteLocalTitle,
      body: remote ? l10n.detailDeleteBody : l10n.detailDeleteLocalBody,
      confirmLabel: l10n.detailDelete,
      cancelLabel: l10n.uploadCancel,
    );
    if (!confirmed || !mounted) return;

    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final outcome = await actions.delete(widget.file);
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            outcome == DeleteOutcome.remoteAndLocal
                ? l10n.detailDeleted
                : l10n.detailDeletedLocal,
          ),
        ),
      );
      ref.invalidate(accountVideosProvider);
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
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.78,
      ),
      child: SingleChildScrollView(
        child: FileDetailBody(
        file: widget.file,
        copied: _copied,
        busy: _busy,
        downloading: _downloading,
        error: _error,
        duration: _duration,
        onDuration: (duration) {
          if (mounted && duration != _duration) {
            setState(() => _duration = duration);
          }
        },
        onCopy: _copy,
        onShare: _share,
        onDownload: _download,
        onDelete: _delete,
        ),
      ),
    );
  }
}
