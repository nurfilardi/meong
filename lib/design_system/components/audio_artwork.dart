import 'package:material_ui/material_ui.dart';
import 'package:meong/core/utils/formatters.dart';
import 'package:meong/design_system/components/media_badge.dart';
import 'package:meong/design_system/tokens/colors.dart';
import 'package:meong/design_system/tokens/spacing.dart';
import 'package:meong/design_system/tokens/typography.dart';

/// Thumbnail bawaan Meong untuk file audio.
class AudioArtwork extends StatelessWidget {
  const AudioArtwork({
    super.key,
    this.extension,
    this.duration,
  });

  final String? extension;
  final Duration? duration;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final ext = (extension ?? 'audio').toUpperCase();
    final durationValue = duration;
    final showDuration =
        durationValue != null && durationValue.inMilliseconds > 0;

    return ColoredBox(
      color: palette.accent,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned(
            right: -28,
            top: -28,
            child: Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: palette.onAccent.withValues(alpha: 0.10),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            left: -22,
            bottom: -30,
            child: Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                color: palette.butter.withValues(alpha: 0.24),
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
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: palette.butter,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.graphic_eq_rounded,
                      color: palette.ink,
                      size: 32,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    ext,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.labelMedium.copyWith(
                      color: palette.onAccent,
                      letterSpacing: 1.2,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (showDuration)
            Positioned(
              right: AppSpacing.sm,
              bottom: AppSpacing.sm,
              child: MediaBadge(
                label: Formatters.duration(durationValue!),
                icon: Icons.play_arrow_rounded,
              ),
            ),
        ],
      ),
    );
  }
}
