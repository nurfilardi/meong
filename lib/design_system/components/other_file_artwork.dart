import 'package:material_ui/material_ui.dart';
import 'package:meong/design_system/tokens/colors.dart';
import 'package:meong/design_system/tokens/radius.dart';
import 'package:meong/design_system/tokens/spacing.dart';
import 'package:meong/design_system/tokens/typography.dart';

/// Kartu bawaan untuk file non-media (zip, pdf, dokumen, dll.).
class OtherFileArtwork extends StatelessWidget {
  const OtherFileArtwork({super.key, required this.extension});

  final String? extension;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final ext = (extension ?? 'file').toUpperCase();
    return ColoredBox(
      color: palette.butter,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned(
            right: -24,
            top: -24,
            child: Container(
              width: 104,
              height: 104,
              decoration: BoxDecoration(
                color: palette.coral.withValues(alpha: 0.35),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            left: -18,
            bottom: -24,
            child: Container(
              width: 82,
              height: 82,
              decoration: BoxDecoration(
                color: palette.accent.withValues(alpha: 0.18),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Center(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: palette.card,
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                    ),
                    child: Icon(
                      Icons.insert_drive_file_outlined,
                      color: palette.ink,
                      size: 26,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    ext,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.titleLarge.copyWith(
                      color: palette.ink,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
