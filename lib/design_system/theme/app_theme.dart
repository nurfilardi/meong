import 'package:material_ui/material_ui.dart';
import 'package:meong/design_system/theme/smooth_page_transitions.dart';
import 'package:meong/design_system/tokens/colors.dart';
import 'package:meong/design_system/tokens/radius.dart';
import 'package:meong/design_system/tokens/typography.dart';

/// Membangun ThemeData Meong dari palet.
abstract final class AppTheme {
  static ThemeData build({
    required Brightness brightness,
    required AppPalette palette,
  }) {
    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: palette.accent,
      onPrimary: palette.onAccent,
      secondary: palette.butter,
      onSecondary: palette.ink,
      error: palette.coral,
      onError: palette.onAccent,
      surface: palette.bg,
      onSurface: palette.ink,
      surfaceContainer: palette.card,
      surfaceContainerHigh: palette.card,
      onSurfaceVariant: palette.mute,
      outline: palette.line,
      outlineVariant: palette.line,
    );

    final textTheme = TextTheme(
      displayLarge: AppTypography.displayLarge.copyWith(color: palette.ink),
      displayMedium: AppTypography.displayMedium.copyWith(color: palette.ink),
      headlineSmall: AppTypography.titleLarge.copyWith(color: palette.ink),
      titleLarge: AppTypography.titleLarge.copyWith(color: palette.ink),
      titleMedium: AppTypography.titleMedium.copyWith(color: palette.ink),
      bodyLarge: AppTypography.bodyLarge.copyWith(color: palette.ink),
      bodyMedium: AppTypography.bodyMedium.copyWith(color: palette.ink),
      bodySmall: AppTypography.bodySmall.copyWith(color: palette.mute),
      labelLarge: AppTypography.labelLarge.copyWith(color: palette.ink),
      labelMedium: AppTypography.labelMedium.copyWith(color: palette.mute),
      labelSmall: AppTypography.labelSmall.copyWith(color: palette.mute),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: palette.bg,
      canvasColor: palette.bg,
      cardColor: palette.card,
      dividerColor: palette.line,
      textTheme: textTheme,
      iconTheme: IconThemeData(color: palette.ink, size: 24),
      extensions: <ThemeExtension<dynamic>>[palette],
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: palette.card,
        modalBackgroundColor: palette.card,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppRadius.sheet),
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: palette.ink,
        contentTextStyle: AppTypography.bodyMedium.copyWith(
          color: palette.bg,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: palette.accent,
        selectionColor: palette.accent.withValues(alpha: 0.25),
        selectionHandleColor: palette.accent,
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: <TargetPlatform, PageTransitionsBuilder>{
          TargetPlatform.android: SmoothPageTransitionsBuilder(),
          TargetPlatform.iOS: SmoothPageTransitionsBuilder(),
        },
      ),
      visualDensity: VisualDensity.standard,
    );
  }
}
