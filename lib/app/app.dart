import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:meong/app/di.dart';
import 'package:meong/app/router.dart';
import 'package:meong/design_system/theme/dark_theme.dart';
import 'package:meong/design_system/theme/light_theme.dart';
import 'package:meong/features/onboarding/presentation/pages/onboarding_page.dart';
import 'package:meong/l10n/generated/app_localizations.dart';

class MeongApp extends ConsumerWidget {
  const MeongApp({super.key, this.showOnboarding = false});

  final bool showOnboarding;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      onGenerateTitle: (context) => AppLocalizations.of(context).appName,
      theme: lightTheme,
      darkTheme: darkTheme,
      themeMode: themeMode,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: showOnboarding ? const OnboardingPage() : const AppRouter(),
    );
  }
}
