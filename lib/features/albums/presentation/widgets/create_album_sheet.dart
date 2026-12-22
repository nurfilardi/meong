import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:meong/app/di.dart';
import 'package:meong/core/database/stored_file.dart';
import 'package:meong/core/error/failure.dart';
import 'package:meong/design_system/components/m_button.dart';
import 'package:meong/design_system/components/m_sheet.dart';
import 'package:meong/design_system/tokens/colors.dart';
import 'package:meong/design_system/tokens/radius.dart';
import 'package:meong/design_system/tokens/spacing.dart';
import 'package:meong/features/albums/presentation/controllers/albums_controller.dart';
import 'package:meong/features/albums/presentation/widgets/album_file_picker.dart';
import 'package:meong/l10n/generated/app_localizations.dart';

Future<void> showCreateAlbumSheet(BuildContext context) {
  return showMSheet<void>(
    context,
    builder: (_) => const CreateAlbumSheet(),
  );
}

class CreateAlbumSheet extends ConsumerStatefulWidget {
  const CreateAlbumSheet({super.key});

  @override
  ConsumerState<CreateAlbumSheet> createState() => _CreateAlbumSheetState();
}

class _CreateAlbumSheetState extends ConsumerState<CreateAlbumSheet> {
  final _title = TextEditingController();
  final _description = TextEditingController();
  final _selected = <String>{};
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final title = _title.text.trim();
    if (title.isEmpty) {
      setState(() => _error = l10n.albumTitleRequired);
      return;
    }
    final files = (ref.read(albumFilesProvider).value ?? const <StoredFile>[])
        .where((file) => _selected.contains(file.url))
        .toList(growable: false);
    if (files.isEmpty) {
      setState(() => _error = l10n.albumFilesRequired);
      return;
    }

    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(albumsActionsProvider)
          .create(
            title: title,
            description: _description.text,
            files: files,
          );
      if (!mounted) return;
      ref.invalidate(albumsProvider);
      Navigator.of(context).pop();
      messenger.showSnackBar(SnackBar(content: Text(l10n.albumCreated)));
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
    final userhash = ref.watch(userhashProvider);
    final filesAsync = ref.watch(albumFilesProvider);
    final files = filesAsync.value ?? const <StoredFile>[];

    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.albumCreateTitle, style: textTheme.titleLarge),
          const SizedBox(height: AppSpacing.lg),
          userhash.when(
            loading: () => const Padding(
              padding: EdgeInsets.symmetric(vertical: AppSpacing.xl),
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (_, _) => _NeedUserhash(message: l10n.albumNeedUserhash),
            data: (value) {
              if (value == null) {
                return _NeedUserhash(message: l10n.albumNeedUserhash);
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _Field(controller: _title, hint: l10n.albumTitleHint),
                  const SizedBox(height: AppSpacing.sm),
                  _Field(
                    controller: _description,
                    hint: l10n.albumDescHint,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(l10n.albumPickFiles, style: textTheme.labelMedium),
                  const SizedBox(height: AppSpacing.sm),
                  if (filesAsync.isLoading && files.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(AppSpacing.lg),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else if (files.isEmpty)
                    _NeedUserhash(message: l10n.albumNoFiles)
                  else
                    AlbumFilePicker(
                      files: files,
                      selectedUrls: _selected,
                      onToggle: (url) {
                        setState(() {
                          if (!_selected.add(url)) _selected.remove(url);
                          _error = null;
                        });
                      },
                    ),
                ],
              );
            },
          ),
          if (_error != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              _error!,
              style: textTheme.bodySmall?.copyWith(color: palette.coral),
            ),
          ],
          const SizedBox(height: AppSpacing.lg),
          if (userhash.value != null)
            MButton(
              label: l10n.albumCreate,
              onPressed: _busy ? null : _create,
            ),
        ],
      ),
    );
  }
}

class _Field extends StatelessWidget {
  const _Field({required this.controller, required this.hint});

  final TextEditingController controller;
  final String hint;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return TextField(
      controller: controller,
      enabled: true,
      decoration: InputDecoration(
        hintText: hint,
        filled: true,
        fillColor: palette.bg,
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
    );
  }
}

class _NeedUserhash extends StatelessWidget {
  const _NeedUserhash({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: palette.bg,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: palette.line),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline_rounded, size: 18, color: palette.mute),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              message,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: palette.mute),
            ),
          ),
        ],
      ),
    );
  }
}
