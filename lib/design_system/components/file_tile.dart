import 'package:material_ui/material_ui.dart';
import 'package:meong/design_system/components/file_preview.dart';
import 'package:meong/design_system/tokens/colors.dart';
import 'package:meong/design_system/tokens/radius.dart';
import 'package:meong/design_system/tokens/spacing.dart';
import 'package:meong/design_system/tokens/typography.dart';

/// Tile file bergaya masonry. Media jadi fokus, nama dan ukuran di bawah.
class FileTile extends StatelessWidget {
  const FileTile({
    super.key,
    required this.url,
    required this.name,
    required this.sizeLabel,
    required this.kind,
    this.extension,
    this.onTap,
  });

  final String url;
  final String name;
  final String sizeLabel;
  final FileVisualKind kind;
  final String? extension;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Semantics(
      button: true,
      label: '$name, $sizeLabel',
      child: Material(
        color: palette.card,
        borderRadius: BorderRadius.circular(AppRadius.tile),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FilePreview(url: url, kind: kind, extension: extension),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.smd,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.labelMedium.copyWith(
                          color: palette.ink,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Text(
                      sizeLabel,
                      style: AppTypography.bodySmall.copyWith(
                        color: palette.mute,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
