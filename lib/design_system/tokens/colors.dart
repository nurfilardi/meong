import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

/// Palet warna Meong. Semua warna tampil berasal dari sini.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.bg,
    required this.card,
    required this.line,
    required this.ink,
    required this.mute,
    required this.accent,
    required this.onAccent,
    required this.butter,
    required this.coral,
    required this.lavender,
    required this.nav,
  });

  final Color bg;
  final Color card;
  final Color line;
  final Color ink;
  final Color mute;
  final Color accent;
  final Color onAccent;
  final Color butter;
  final Color coral;
  final Color lavender;
  final Color nav;

  static const AppPalette light = AppPalette(
    bg: Color(0xFFF6F1EA),
    card: Color(0xFFFFFDF9),
    line: Color(0xFFE7DDD0),
    ink: Color(0xFF2B1D14),
    mute: Color(0xFF857467),
    accent: Color(0xFF0F6B70),
    onAccent: Color(0xFFFFFDF9),
    butter: Color(0xFFF4D58D),
    coral: Color(0xFFE8806A),
    lavender: Color(0xFFC9BFE8),
    nav: Color(0xE6FFFDF9),
  );

  static const AppPalette dark = AppPalette(
    bg: Color(0xFF17110D),
    card: Color(0xFF241B15),
    line: Color(0xFF3A2D23),
    ink: Color(0xFFF6F1EA),
    mute: Color(0xFFA8988A),
    accent: Color(0xFF63C5C0),
    onAccent: Color(0xFF0D2A2B),
    butter: Color(0xFFF4D58D),
    coral: Color(0xFFE8806A),
    lavender: Color(0xFFC9BFE8),
    nav: Color(0xE6241B15),
  );

  @override
  AppPalette copyWith({
    Color? bg,
    Color? card,
    Color? line,
    Color? ink,
    Color? mute,
    Color? accent,
    Color? onAccent,
    Color? butter,
    Color? coral,
    Color? lavender,
    Color? nav,
  }) {
    return AppPalette(
      bg: bg ?? this.bg,
      card: card ?? this.card,
      line: line ?? this.line,
      ink: ink ?? this.ink,
      mute: mute ?? this.mute,
      accent: accent ?? this.accent,
      onAccent: onAccent ?? this.onAccent,
      butter: butter ?? this.butter,
      coral: coral ?? this.coral,
      lavender: lavender ?? this.lavender,
      nav: nav ?? this.nav,
    );
  }

  @override
  AppPalette lerp(covariant ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    return AppPalette(
      bg: Color.lerp(bg, other.bg, t)!,
      card: Color.lerp(card, other.card, t)!,
      line: Color.lerp(line, other.line, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      mute: Color.lerp(mute, other.mute, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      onAccent: Color.lerp(onAccent, other.onAccent, t)!,
      butter: Color.lerp(butter, other.butter, t)!,
      coral: Color.lerp(coral, other.coral, t)!,
      lavender: Color.lerp(lavender, other.lavender, t)!,
      nav: Color.lerp(nav, other.nav, t)!,
    );
  }
}

extension AppPaletteContext on BuildContext {
  AppPalette get palette =>
      Theme.of(this).extension<AppPalette>() ?? AppPalette.light;
}
