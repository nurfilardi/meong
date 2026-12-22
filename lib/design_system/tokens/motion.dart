import 'package:flutter/physics.dart';
import 'package:material_ui/material_ui.dart';

/// Kurva spring untuk gerakan yang lembut dan responsif.
class SprungCurve extends Curve {
  SprungCurve({
    double damping = 22,
    double stiffness = 260,
    double mass = 1,
    double velocity = 0,
  }) : _sim = SpringSimulation(
         SpringDescription(mass: mass, stiffness: stiffness, damping: damping),
         0,
         1,
         velocity,
       );

  final SpringSimulation _sim;

  @override
  double transformInternal(double t) {
    if (t <= 0) return 0;
    if (t >= 1) return 1;
    return _sim.x(t) + t * (1 - _sim.x(1.0));
  }
}

/// Durasi dan kurva animasi Meong.
abstract final class AppMotion {
  static const Duration fast = Duration(milliseconds: 150);
  static const Duration normal = Duration(milliseconds: 260);
  static const Duration slow = Duration(milliseconds: 420);
  static const Duration sheet = Duration(milliseconds: 350);
  static const Duration intro = Duration(milliseconds: 600);
  static const Duration page = Duration(milliseconds: 380);
  static const Duration splash = Duration(milliseconds: 1500);
  static const Duration splashGate = Duration(milliseconds: 1400);
  static const Duration confetti = Duration(milliseconds: 900);
  static const Duration typingStep = Duration(milliseconds: 45);
  static const Duration sfxPopDelay = Duration(milliseconds: 300);
  static const Duration eatDelay = Duration(milliseconds: 350);
  static const Duration onboardingFinishDelay = Duration(milliseconds: 1900);

  static const Curve standard = Curves.easeOutCubic;
  static const Curve confettiCurve = Cubic(0.1, 0.8, 0.3, 1);
  static const Curve sheetCurve = Cubic(0.2, 0.8, 0.2, 1);
  static const Curve pop = Cubic(0.3, 1.6, 0.5, 1);
  static const Curve introCurve = Cubic(0.7, 0, 0.2, 1);
  static final Curve sprung = SprungCurve();
}
