import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:meong/core/config/env.dart';

/// Lingkungan aktif; di-override di bootstrap.
final appEnvProvider = Provider<AppEnv>((ref) => AppEnv.prod);

/// Mode tema aplikasi (system/light/dark).
final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(
  ThemeModeNotifier.new,
);

class ThemeModeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() => ThemeMode.system;

  void setMode(ThemeMode mode) {
    state = mode;
  }
}
