import 'package:material_ui/material_ui.dart';

/// Durasi dan kurva animasi Meong.
abstract final class AppMotion {
  static const Duration fast = Duration(milliseconds: 150);
  static const Duration normal = Duration(milliseconds: 250);
  static const Duration slow = Duration(milliseconds: 350);
  static const Duration sheet = Duration(milliseconds: 350);
  static const Duration intro = Duration(milliseconds: 600);
  static const Duration confetti = Duration(milliseconds: 900);

  static const Curve standard = Curves.easeOutCubic;
  static const Curve sheetCurve = Cubic(0.2, 0.8, 0.2, 1);
  static const Curve pop = Cubic(0.3, 1.6, 0.5, 1);
  static const Curve introCurve = Cubic(0.7, 0, 0.2, 1);
}
