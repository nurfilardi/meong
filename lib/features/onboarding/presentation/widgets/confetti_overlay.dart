import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:meong/design_system/tokens/colors.dart';
import 'package:meong/design_system/tokens/motion.dart';
import 'package:meong/design_system/tokens/radius.dart';

/// Ledakan konfeti singkat saat file "dimakan" kotak.
class ConfettiOverlay extends StatelessWidget {
  const ConfettiOverlay({super.key, required this.animation});

  final Animation<double> animation;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: animation,
        builder: (context, _) {
          return SizedBox.expand(
            child: CustomPaint(
              painter: _ConfettiPainter(
                progress: animation.value,
                palette: palette,
              ),
            ),
          );
        },
      ),
    );
  }
}

class _ConfettiPainter extends CustomPainter {
  const _ConfettiPainter({required this.progress, required this.palette});

  final double progress;
  final AppPalette palette;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0 || progress >= 1) return;
    final t = AppMotion.confettiCurve.transform(progress);
    final random = math.Random(7);
    final center = size.center(Offset.zero);
    final colors = <Color>[
      palette.accent,
      palette.butter,
      palette.coral,
      palette.lavender,
    ];

    for (var i = 0; i < 32; i++) {
      final dx = (random.nextDouble() * 2 - 1) * size.width * 0.42;
      final dy = (random.nextDouble() * 2 - 1) * size.height * 0.42;
      final width = 7 + random.nextDouble() * 4;
      final height = 7 + random.nextDouble() * 4;
      final rotation = (random.nextDouble() * 2 - 1) * 7 * t;
      final position = center + Offset(dx * t, dy * t + 80 * t * t);
      final paint = Paint()
        ..color = colors[(i ~/ 8) % colors.length].withValues(
          alpha: (1 - t).clamp(0.0, 1.0),
        );

      canvas.save();
      canvas.translate(position.dx, position.dy);
      canvas.rotate(rotation);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset.zero,
            width: width,
            height: height,
          ),
          const Radius.circular(AppRadius.confetti),
        ),
        paint,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.palette != palette;
  }
}
