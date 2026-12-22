import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:meong/design_system/tokens/colors.dart';
import 'package:meong/design_system/tokens/motion.dart';
import 'package:meong/design_system/tokens/radius.dart';
import 'package:meong/design_system/tokens/spacing.dart';
import 'package:meong/design_system/tokens/typography.dart';

/// Kartu file contoh yang bisa diseret ke kotak.
class DragFileCard extends StatelessWidget {
  const DragFileCard({
    super.key,
    required this.label,
    required this.offset,
    required this.eating,
    required this.onTap,
    required this.onPanUpdate,
    required this.onPanEnd,
  });

  final String label;
  final Offset offset;
  final bool eating;
  final VoidCallback onTap;
  final GestureDragUpdateCallback onPanUpdate;
  final GestureDragEndCallback onPanEnd;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return IgnorePointer(
      ignoring: eating,
      child: Semantics(
        button: true,
        label: label,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          onPanUpdate: onPanUpdate,
          onPanEnd: onPanEnd,
          child: TweenAnimationBuilder<Offset>(
            tween: Tween<Offset>(end: offset),
            duration: eating ? AppMotion.slow : Duration.zero,
            curve: AppMotion.standard,
            builder: (context, current, child) {
              return Transform.translate(
                offset: current,
                child: Transform.rotate(
                  angle: current.dx / 12 * math.pi / 180,
                  child: child,
                ),
              );
            },
            child: AnimatedScale(
              scale: eating ? 0.2 : 1,
              duration: AppMotion.slow,
              curve: AppMotion.standard,
              child: AnimatedOpacity(
                opacity: eating ? 0 : 1,
                duration: AppMotion.slow,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.xxl,
                    vertical: AppSpacing.mlg,
                  ),
                  decoration: BoxDecoration(
                    color: palette.butter,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  child: Text(
                    label,
                    style: AppTypography.labelLarge.copyWith(
                      color: palette.ink,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
