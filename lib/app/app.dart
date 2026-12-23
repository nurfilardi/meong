import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:meong/app/di.dart';
import 'package:meong/app/router.dart';
import 'package:meong/app/splash_gate.dart';
import 'package:meong/design_system/components/meong_mascot.dart';
import 'package:meong/design_system/theme/dark_theme.dart';
import 'package:meong/design_system/theme/light_theme.dart';
import 'package:meong/design_system/tokens/colors.dart';
import 'package:meong/features/auth/presentation/pages/auth_page.dart';
import 'package:meong/features/onboarding/presentation/pages/onboarding_page.dart';
import 'package:meong/features/share/presentation/widgets/share_intent_listener.dart';
import 'package:meong/l10n/generated/app_localizations.dart';

class MeongApp extends ConsumerWidget {
  const MeongApp({
    super.key,
    this.showOnboarding = false,
    this.listenForShares = false,
    this.showSplash = false,
    this.requireLogin = false,
  });

  final bool showOnboarding;
  final bool listenForShares;
  final bool showSplash;
  final bool requireLogin;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final locale = ref.watch(localeProvider);
    final gate = AuthGate(
      showOnboarding: showOnboarding,
      listenForShares: listenForShares,
      requireLogin: requireLogin,
    );
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      onGenerateTitle: (context) => AppLocalizations.of(context).appName,
      theme: lightTheme,
      darkTheme: darkTheme,
      themeMode: themeMode,
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: showSplash ? SplashGate(child: gate) : gate,
    );
  }
}

/// Menentukan layar awal: login wajib, sambutan pertama, atau aplikasi.
class AuthGate extends ConsumerWidget {
  const AuthGate({
    super.key,
    required this.showOnboarding,
    required this.listenForShares,
    required this.requireLogin,
  });

  final bool showOnboarding;
  final bool listenForShares;
  final bool requireLogin;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (requireLogin) {
      final auth = ref.watch(authSessionProvider);
      if (auth.isLoading) return const _AuthLoadingView();
      if (auth.hasError || auth.value == null) return const AuthPage();
    }
    if (showOnboarding) {
      final seen = ref.watch(onboardingSeenProvider);
      if (seen.isLoading) return const _AuthLoadingView();
      if (seen.value != true) return const OnboardingPage();
    }
    const router = AppRouter();
    return listenForShares
        ? const ShareIntentListener(child: router)
        : router;
  }
}

class _AuthLoadingView extends StatelessWidget {
  const _AuthLoadingView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.palette.bg,
      body: const Center(child: MeongMascot(height: 180)),
    );
  }
}
