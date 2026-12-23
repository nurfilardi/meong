import 'package:material_ui/material_ui.dart';
import 'package:meong/design_system/components/cat_box.dart';
import 'package:meong/design_system/tokens/colors.dart';

/// Maskot Meong berukuran tetap; tangannya menutup mata saat [covering] true.
class MeongMascot extends StatelessWidget {
  const MeongMascot({super.key, this.covering = false, this.height = 180});

  final bool covering;
  final double height;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return SizedBox(
      width: height * 260 / 240,
      height: height,
      child: RepaintBoundary(
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0, end: covering ? 1 : 0),
          duration: const Duration(milliseconds: 320),
          curve: Curves.easeInOutCubic,
          builder: (context, cover, _) => CustomPaint(
            painter: CatBoxPainter(
              open: 1,
              eyeOffset: Offset.zero,
              palette: palette,
            ),
            foregroundPainter: _PawPainter(cover: cover, palette: palette),
          ),
        ),
      ),
    );
  }
}

class _PawPainter extends CustomPainter {
  const _PawPainter({required this.cover, required this.palette});

  final double cover;
  final AppPalette palette;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 260, size.height / 240);
    final fill = Paint()..color = palette.ink;
    final outline = Paint()
      ..color = palette.bg
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    final toe = Paint()
      ..color = palette.bg
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;

    for (final side in const <double>[-1, 1]) {
      final center = Offset.lerp(
        Offset(130 + side * 34, 114),
        Offset(130 + side * 19, 89),
        cover,
      )!;
      final paw = Rect.fromCenter(center: center, width: 34, height: 30);
      canvas.drawOval(paw, fill);
      canvas.drawOval(paw, outline);
      for (final dx in const <double>[-6, 6]) {
        canvas.drawLine(
          center + Offset(dx, -12),
          center + Offset(dx, -6),
          toe,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_PawPainter old) =>
      old.cover != cover || old.palette != palette;
}
