import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:meong/core/database/stored_file.dart';
import 'package:meong/design_system/components/m_sheet.dart';
import 'package:meong/design_system/tokens/colors.dart';
import 'package:meong/design_system/tokens/motion.dart';
import 'package:meong/design_system/tokens/radius.dart';
import 'package:meong/design_system/tokens/spacing.dart';
import 'package:meong/design_system/tokens/typography.dart';
import 'package:meong/features/upload/domain/upload_source.dart';
import 'package:meong/features/upload/presentation/controllers/upload_controller.dart';
import 'package:meong/features/upload/presentation/widgets/upload_status_views.dart';
import 'package:meong/design_system/components/url_input_dialog.dart';
import 'package:meong/l10n/generated/app_localizations.dart';

Future<StoredFile?> showUploadSheet(
  BuildContext context, {
  bool returnOnSuccess = false,
}) {
  return showMSheet<StoredFile?>(
    context,
    builder: (sheetContext) =>
        UploadSheet(returnOnSuccess: returnOnSuccess),
  );
}

class UploadSheet extends ConsumerStatefulWidget {
  const UploadSheet({super.key, this.returnOnSuccess = false});

  final bool returnOnSuccess;

  @override
  ConsumerState<UploadSheet> createState() => _UploadSheetState();
}

class _UploadSheetState extends ConsumerState<UploadSheet> {
  @override
  void initState() {
    super.initState();
    ref.read(uploadControllerProvider.notifier).resetIfFinished();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<UploadState>(uploadControllerProvider, (previous, next) {
      if (widget.returnOnSuccess && next is UploadSuccess) {
        Navigator.of(context).pop(next.file);
      }
    });
    final state = ref.watch(uploadControllerProvider);

    return AnimatedSwitcher(
      duration: AppMotion.normal,
      child: switch (state) {
        UploadIdle() => _SourcePicker(
          key: const ValueKey('upload-source'),
          onGallery: () {
            ref.read(uploadControllerProvider.notifier).pick(UploadSource.gallery);
          },
          onFile: () {
            ref.read(uploadControllerProvider.notifier).pick(UploadSource.file);
          },
          onUrl: () async {
            final url = await showUrlInputDialog(
              context,
              title: AppLocalizations.of(context).uploadUrlTitle,
              hint: AppLocalizations.of(context).uploadUrlHint,
              submitLabel: AppLocalizations.of(context).uploadStart,
            );
            if (url == null || !context.mounted) return;
            await ref.read(uploadControllerProvider.notifier).uploadUrl(url);
          },
        ),
        UploadPicking() => const UploadPickingView(
          key: ValueKey('upload-picking'),
        ),
        UploadInProgress(:final fileName, :final progress) =>
          UploadProgressView(
            key: const ValueKey('upload-progress'),
            fileName: fileName,
            progress: progress,
          ),
        UploadSuccess(:final file) => UploadSuccessView(
          key: const ValueKey('upload-success'),
          file: file,
          onAnother: () => ref.read(uploadControllerProvider.notifier).reset(),
        ),
        UploadFailure(:final failure) => UploadFailureView(
          key: const ValueKey('upload-failure'),
          failure: failure,
          onRetry: () => ref.read(uploadControllerProvider.notifier).reset(),
        ),
      },
    );
  }
}

class _SourcePicker extends StatelessWidget {
  const _SourcePicker({
    super.key,
    required this.onGallery,
    required this.onFile,
    required this.onUrl,
  });

  final VoidCallback onGallery;
  final VoidCallback onFile;
  final VoidCallback onUrl;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.uploadTitle, style: textTheme.titleLarge),
        const SizedBox(height: AppSpacing.xs),
        Text(
          l10n.uploadPickSource,
          style: textTheme.bodyMedium?.copyWith(color: palette.mute),
        ),
        const SizedBox(height: AppSpacing.xl),
        Row(
          children: [
            Expanded(
              child: _SourceButton(
                icon: Icons.photo_library_outlined,
                label: l10n.uploadGallery,
                onTap: onGallery,
              ),
            ),
            const SizedBox(width: AppSpacing.smd),
            Expanded(
              child: _SourceButton(
                icon: Icons.insert_drive_file_outlined,
                label: l10n.uploadFile,
                onTap: onFile,
              ),
            ),
            const SizedBox(width: AppSpacing.smd),
            Expanded(
              child: _SourceButton(
                icon: Icons.link_rounded,
                label: l10n.uploadUrl,
                onTap: onUrl,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _SourceButton extends StatelessWidget {
  const _SourceButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Semantics(
      button: true,
      label: label,
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(AppRadius.tile),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.page),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadius.tile),
              border: Border.all(color: palette.line),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 24, color: palette.ink),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.labelMedium.copyWith(
                    color: palette.ink,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
