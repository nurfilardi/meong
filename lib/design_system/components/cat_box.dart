import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:meong/design_system/tokens/colors.dart';
import 'package:meong/design_system/tokens/radius.dart';

class CatBoxPainter extends CustomPainter {
  const CatBoxPainter({
    required this.open,
    required this.eyeOffset,
    required this.palette,
  });

  final double open;
  final Offset eyeOffset;
  final AppPalette palette;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 260, size.height / 240);

    final shadow = Paint()..color = palette.ink.withValues(alpha: 0.12);
    canvas.drawOval(
      const Rect.fromLTWH(58, 214, 144, 16),
      shadow,
    );

    final lid = Path()
      ..moveTo(45, 110)
      ..lineTo(57, 88)
      ..lineTo(203, 88)
      ..lineTo(215, 110)
      ..close();
    canvas.drawPath(
      lid,
      Paint()..color = palette.ink.withValues(alpha: 0.18),
    );

    canvas.save();
    canvas.translate(0, (1 - open) * 95);
    final head = Path()
      ..moveTo(82, 112)
      ..lineTo(82, 42)
      ..lineTo(114, 64)
      ..lineTo(146, 64)
      ..lineTo(178, 42)
      ..lineTo(178, 112)
      ..close();
    canvas.drawPath(head, Paint()..color = palette.ink);
    canvas.drawPath(
      head,
      Paint()
        ..color = palette.bg
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeJoin = StrokeJoin.round,
    );

    for (final center in const <Offset>[Offset(112, 90), Offset(148, 90)]) {
      canvas.drawCircle(center, 11, Paint()..color = palette.butter);
      canvas.drawCircle(
        center + eyeOffset,
        5,
        Paint()..color = palette.ink,
      );
    }
    final nose = Path()
      ..moveTo(125, 103)
      ..lineTo(135, 103)
      ..lineTo(130, 109)
      ..close();
    canvas.drawPath(nose, Paint()..color = palette.coral);
    canvas.restore();

    final body = RRect.fromRectAndRadius(
      const Rect.fromLTWH(45, 110, 170, 120),
      const Radius.circular(AppRadius.sm),
    );
    canvas.drawRRect(body, Paint()..color = palette.butter);
    canvas.drawRect(
      const Rect.fromLTWH(118, 110, 24, 40),
      Paint()..color = palette.accent,
    );

    final flapAngle = open * 125 * math.pi / 180;
    canvas.save();
    canvas.translate(45, 110);
    canvas.rotate(-flapAngle);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(0, -18, 85, 18),
        const Radius.circular(AppRadius.confetti),
      ),
      Paint()..color = palette.coral,
    );
    canvas.restore();

    canvas.save();
    canvas.translate(215, 110);
    canvas.rotate(flapAngle);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-85, -18, 85, 18),
        const Radius.circular(AppRadius.confetti),
      ),
      Paint()..color = palette.coral.withValues(alpha: 0.82),
    );
    canvas.restore();

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CatBoxPainter oldDelegate) {
    return oldDelegate.open != open ||
        oldDelegate.eyeOffset != eyeOffset ||
        oldDelegate.palette != palette;
  }
}
