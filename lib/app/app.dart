import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:meong/app/di.dart';
import 'package:meong/app/router.dart';
import 'package:meong/app/splash_gate.dart';
import 'package:meong/design_system/theme/dark_theme.dart';
import 'package:meong/design_system/theme/light_theme.dart';
import 'package:meong/features/onboarding/presentation/pages/onboarding_page.dart';
import 'package:meong/features/share/presentation/widgets/share_intent_listener.dart';
import 'package:meong/l10n/generated/app_localizations.dart';

class MeongApp extends ConsumerWidget {
  const MeongApp({
    super.key,
    this.showOnboarding = false,
    this.listenForShares = false,
    this.showSplash = false,
  });

  final bool showOnboarding;
  final bool listenForShares;
  final bool showSplash;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    const router = AppRouter();
    final Widget home = showOnboarding ? const OnboardingPage() : router;
    final Widget content = listenForShares && !showOnboarding
        ? ShareIntentListener(child: router)
        : home;

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      onGenerateTitle: (context) => AppLocalizations.of(context).appName,
      theme: lightTheme,
      darkTheme: darkTheme,
      themeMode: themeMode,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: showSplash ? SplashGate(child: content) : content,
    );
  }
}
