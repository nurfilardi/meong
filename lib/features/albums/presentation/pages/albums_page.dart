import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:meong/app/di.dart';
import 'package:meong/core/database/album.dart';
import 'package:meong/core/error/failure.dart';
import 'package:meong/design_system/components/m_button.dart';
import 'package:meong/design_system/components/url_input_dialog.dart';
import 'package:meong/design_system/tokens/colors.dart';
import 'package:meong/design_system/tokens/spacing.dart';
import 'package:meong/features/albums/presentation/controllers/albums_controller.dart';
import 'package:meong/features/albums/presentation/widgets/album_detail_sheet.dart';
import 'package:meong/features/albums/presentation/widgets/album_tile.dart';
import 'package:meong/features/albums/presentation/widgets/create_album_sheet.dart';
import 'package:meong/l10n/generated/app_localizations.dart';

class AlbumsPage extends ConsumerWidget {
  const AlbumsPage({super.key});

  Future<void> _importAlbum(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final url = await showUrlInputDialog(
      context,
      title: l10n.albumImportTitle,
      hint: l10n.albumImportHint,
      submitLabel: l10n.albumImportAction,
    );
    if (url == null || !context.mounted) return;
    try {
      await ref.read(albumsActionsProvider).importUrl(url);
      ref.invalidate(albumsProvider);
      ref.read(homeTabProvider.notifier).select(0);
      messenger.showSnackBar(SnackBar(content: Text(l10n.albumImported)));
    } on Failure catch (failure) {
      messenger.showSnackBar(
        SnackBar(content: Text(failure.message(l10n))),
      );
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.errorUnknown)));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final albumsAsync = ref.watch(albumsProvider);
    final albums = albumsAsync.value ?? const <Album>[];

    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.page,
          AppSpacing.xxxl,
          AppSpacing.page,
          0,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l10n.albumsTitle, style: textTheme.displayLarge),
                      const SizedBox(height: AppSpacing.xxs),
                      Text(
                        l10n.albumCount(albums.length),
                        style: textTheme.bodySmall?.copyWith(
                          color: palette.mute,
                        ),
                      ),
                    ],
                  ),
                ),
                MButton(
                  label: l10n.albumNew,
                  icon: Icons.add_rounded,
                  expanded: false,
                  onPressed: () => showCreateAlbumSheet(context),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            MButton(
              label: l10n.albumImport,
              icon: Icons.link_rounded,
              variant: MButtonVariant.ghost,
              onPressed: () => _importAlbum(context, ref),
            ),
            const SizedBox(height: AppSpacing.xl),
            Expanded(
              child: albumsAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, stack) => Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        error is Failure
                            ? error.message(l10n)
                            : l10n.errorStorage,
                        style: textTheme.bodyMedium?.copyWith(
                          color: palette.mute,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      SizedBox(
                        width: 160,
                        child: MButton(
                          label: l10n.retry,
                          onPressed: () => ref.invalidate(albumsProvider),
                        ),
                      ),
                    ],
                  ),
                ),
                data: (items) {
                  if (items.isEmpty) {
                    return _AlbumsEmpty(
                      title: l10n.albumsEmptyTitle,
                      body: l10n.albumsEmptyBody,
                    );
                  }
                  return ListView.separated(
                    padding: const EdgeInsets.only(
                      bottom: AppSpacing.bottomClearance,
                    ),
                    itemCount: items.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: AppSpacing.sm),
                    itemBuilder: (context, index) {
                      final album = items[index];
                      return AlbumTile(
                        album: album,
                        onTap: () => showAlbumDetailSheet(context, album),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AlbumsEmpty extends StatelessWidget {
  const _AlbumsEmpty({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.bottomClearance),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.folder_open_rounded, size: 48, color: palette.mute),
            const SizedBox(height: AppSpacing.md),
            Text(title, style: textTheme.titleLarge),
            const SizedBox(height: AppSpacing.xs),
            Text(
              body,
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium?.copyWith(color: palette.mute),
            ),
          ],
        ),
      ),
    );
  }
}
