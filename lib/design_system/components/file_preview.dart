import 'package:material_ui/material_ui.dart';
import 'package:meong/design_system/tokens/colors.dart';
import 'package:meong/design_system/tokens/radius.dart';
import 'package:meong/design_system/tokens/spacing.dart';
import 'package:meong/design_system/tokens/typography.dart';

enum FileVisualKind { image, video, audio, other }

/// Preview visual file; dipakai di grid dan detail.
class FilePreview extends StatelessWidget {
  const FilePreview({super.key, required this.kind, this.extension});

  final FileVisualKind kind;
  final String? extension;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return switch (kind) {
      FileVisualKind.image => Stack(
        fit: StackFit.expand,
        children: [
          ColoredBox(color: palette.coral),
          Align(
            alignment: const Alignment(-0.35, -0.2),
            child: Container(
              width: 76,
              height: 76,
              decoration: BoxDecoration(
                color: palette.butter,
                shape: BoxShape.circle,
              ),
            ),
          ),
          Align(
            alignment: const Alignment(0, 1.6),
            child: Transform.rotate(
              angle: -0.14,
              child: FractionallySizedBox(
                widthFactor: 1.5,
                heightFactor: 0.55,
                child: ColoredBox(color: palette.accent),
              ),
            ),
          ),
        ],
      ),
      FileVisualKind.video => ColoredBox(
        color: palette.lavender,
        child: Center(
          child: Icon(Icons.play_arrow_rounded, size: 44, color: palette.ink),
        ),
      ),
      FileVisualKind.audio => ColoredBox(
        color: palette.ink,
        child: Center(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              for (final height in const [18.0, 38.0, 26.0, 52.0, 32.0, 14.0])
                Container(
                  width: 5,
                  height: height,
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  decoration: BoxDecoration(
                    color: palette.coral,
                    borderRadius: BorderRadius.circular(AppSpacing.xs),
                  ),
                ),
            ],
          ),
        ),
      ),
      FileVisualKind.other => ColoredBox(
        color: palette.butter,
        child: Center(
          child: Text(
            (extension ?? 'FILE').toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.displayMedium.copyWith(color: palette.ink),
          ),
        ),
      ),
    };
  }
}
