import 'package:material_ui/material_ui.dart';
import 'package:meong/design_system/components/m_button.dart';
import 'package:meong/design_system/components/language_selector.dart';
import 'package:meong/design_system/components/meong_mascot.dart';
import 'package:meong/design_system/tokens/colors.dart';
import 'package:meong/design_system/tokens/motion.dart';
import 'package:meong/design_system/tokens/radius.dart';
import 'package:meong/design_system/tokens/spacing.dart';
import 'package:meong/features/onboarding/presentation/widgets/confetti_overlay.dart';
import 'package:meong/features/onboarding/presentation/widgets/drag_file_card.dart';
import 'package:meong/l10n/generated/app_localizations.dart';

/// Tampilan sambutan: judul, maskot Meong, beri makan, konfeti.
class OnboardingView extends StatelessWidget {
  const OnboardingView({
    super.key,
    required this.boxKey,
    required this.fileKey,
    required this.title,
    required this.step,
    required this.eating,
    required this.fileName,
    required this.dragOffset,
    required this.confetti,
    required this.languageCode,
    required this.onLanguageSelected,
    required this.onOpenMascot,
    required this.onFeed,
    required this.onSkipUpload,
  });

  final GlobalKey boxKey;
  final GlobalKey fileKey;
  final String title;
  final int step;
  final bool eating;
  final String? fileName;
  final Offset dragOffset;
  final Animation<double> confetti;
  final String languageCode;
  final ValueChanged<String> onLanguageSelected;
  final VoidCallback onOpenMascot;
  final VoidCallback onFeed;
  final VoidCallback onSkipUpload;

  String _subtitle(AppLocalizations l10n) {
    if (step == 0) return l10n.onboardingTapBox;
    if (step == 1) return l10n.onboardingFeedMe;
    return eating ? l10n.onboardingReady : l10n.onboardingFeedMe;
  }

  Widget _buildFoot(AppLocalizations l10n) {
    if (step == 0) {
      return const SizedBox.shrink(key: ValueKey('foot-0'));
    }
    if (step == 1) {
      return Column(
        key: const ValueKey('foot-1'),
        mainAxisSize: MainAxisSize.min,
        children: [
          MButton(
            label: l10n.onboardingFeedMe,
            icon: Icons.restaurant_rounded,
            expanded: false,
            onPressed: onFeed,
          ),
          const SizedBox(height: AppSpacing.xs),
          TextButton(onPressed: onSkipUpload, child: Text(l10n.onboardingSkip)),
        ],
      );
    }
    final name = fileName;
    if (name == null) return const SizedBox.shrink();
    return DragFileCard(
      key: fileKey,
      label: name,
      offset: dragOffset,
      eating: eating,
      onTap: onFeed,
      onPanUpdate: (_) {},
      onPanEnd: (_) {},
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: palette.bg,
      body: Stack(
        children: [
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.xxl,
                0,
                AppSpacing.xxl,
                AppSpacing.xxl,
              ),
              child: Column(
                children: [
                  const SizedBox(height: 48),
                  ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 40),
                    child: Text(
                      title,
                      textAlign: TextAlign.center,
                      style: textTheme.displayMedium,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    _subtitle(l10n),
                    textAlign: TextAlign.center,
                    style: textTheme.bodyMedium?.copyWith(
                      color: palette.mute,
                    ),
                  ),
                  Expanded(
                    child: Center(
                      child: Semantics(
                        button: step == 0,
                        label: l10n.onboardingTapBox,
                        child: GestureDetector(
                          key: boxKey,
                          behavior: HitTestBehavior.opaque,
                          onTap: step == 0
                              ? onOpenMascot
                              : (step == 1 && !eating ? onFeed : null),
                          child: MeongMascot(height: 230),
                        ),
                      ),
                    ),
                  ),
                  ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 64),
                    child: Center(
                      child: AnimatedSwitcher(
                        duration: AppMotion.normal,
                        switchInCurve: AppMotion.standard,
                        switchOutCurve: Curves.easeInCubic,
                        transitionBuilder: (child, animation) =>
                            FadeTransition(
                              opacity: animation,
                              child: SlideTransition(
                                position: Tween<Offset>(
                                  begin: const Offset(0, 0.08),
                                  end: Offset.zero,
                                ).animate(animation),
                                child: child,
                              ),
                            ),
                        child: _buildFoot(l10n),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (var i = 0; i < 3; i++)
                        AnimatedContainer(
                          duration: AppMotion.normal,
                          curve: AppMotion.standard,
                          width: i == step ? 22 : 6,
                          height: 6,
                          margin: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.xxs,
                          ),
                          decoration: BoxDecoration(
                            color: i == step
                                ? palette.accent
                                : palette.line,
                            borderRadius: BorderRadius.circular(
                              AppRadius.pill,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            top: 0,
            right: 0,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.only(
                  top: AppSpacing.xs,
                  right: AppSpacing.md,
                ),
                child: LanguageSelector(
                  languageCode: languageCode,
                  onSelected: onLanguageSelected,
                  compact: true,
                ),
              ),
            ),
          ),
          Positioned.fill(child: ConfettiOverlay(animation: confetti)),
        ],
      ),
    );
  }
}
