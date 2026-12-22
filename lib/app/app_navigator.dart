import 'package:material_ui/material_ui.dart';
import 'package:meong/features/onboarding/presentation/pages/onboarding_page.dart';

/// Buka ulang sambutan dalam mode putar ulang.
Future<void> openOnboardingReplay(BuildContext context) {
  return Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => const OnboardingPage(isReplay: true),
    ),
  );
}
