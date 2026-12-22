import 'package:material_ui/material_ui.dart';
import 'package:meong/design_system/tokens/colors.dart';
import 'package:meong/design_system/tokens/motion.dart';
import 'package:meong/design_system/tokens/radius.dart';
import 'package:meong/design_system/tokens/spacing.dart';
import 'package:meong/features/onboarding/presentation/widgets/cat_box.dart';
import 'package:meong/features/onboarding/presentation/widgets/confetti_overlay.dart';
import 'package:meong/features/onboarding/presentation/widgets/drag_file_card.dart';
import 'package:meong/features/onboarding/presentation/widgets/onboarding_userhash_field.dart';
import 'package:meong/l10n/generated/app_localizations.dart';

/// Tampilan sambutan: judul, kotak kucing, input userhash / kartu file, konfeti.
class OnboardingView extends StatelessWidget {
  const OnboardingView({
    super.key,
    required this.boxKey,
    required this.fileKey,
    required this.title,
    required this.step,
    required this.opened,
    required this.eating,
    required this.eyeOffset,
    required this.dragOffset,
    required this.userhashController,
    required this.userhashFocus,
    required this.confetti,
    required this.onSkip,
    required this.onOpenBox,
    required this.onTrackEyes,
    required this.onUserhashSubmitted,
    required this.onEat,
    required this.onPanUpdate,
    required this.onPanEnd,
  });

  final GlobalKey boxKey;
  final GlobalKey fileKey;
  final String title;
  final int step;
  final bool opened;
  final bool eating;
  final Offset eyeOffset;
  final Offset dragOffset;
  final TextEditingController userhashController;
  final FocusNode userhashFocus;
  final Animation<double> confetti;
  final VoidCallback onSkip;
  final VoidCallback onOpenBox;
  final void Function(PointerEvent event) onTrackEyes;
  final VoidCallback onUserhashSubmitted;
  final VoidCallback onEat;
  final GestureDragUpdateCallback onPanUpdate;
  final GestureDragEndCallback onPanEnd;

  String _subtitle(AppLocalizations l10n) {
    return switch (step) {
      0 => l10n.onboardingTapBox,
      1 => l10n.onboardingAskUserhash,
      _ => eating ? l10n.onboardingReady : l10n.onboardingDragFile,
    };
  }

  Widget _buildFoot(AppLocalizations l10n) {
    return switch (step) {
      0 => const SizedBox.shrink(),
      1 => OnboardingUserhashField(
        controller: userhashController,
        focusNode: userhashFocus,
        hint: l10n.onboardingUserhashHint,
        onSubmitted: onUserhashSubmitted,
      ),
      _ => DragFileCard(
        key: fileKey,
        label: l10n.onboardingFileName,
        offset: dragOffset,
        eating: eating,
        onTap: onEat,
        onPanUpdate: onPanUpdate,
        onPanEnd: onPanEnd,
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;

    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: onTrackEyes,
      onPointerMove: onTrackEyes,
      onPointerHover: onTrackEyes,
      child: Scaffold(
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
                        child: FittedBox(
                          fit: BoxFit.contain,
                          child: Semantics(
                            button: !opened,
                            label: l10n.onboardingTapBox,
                            child: GestureDetector(
                              key: boxKey,
                              behavior: HitTestBehavior.opaque,
                              onTap: opened ? null : onOpenBox,
                              child: CatBox(
                                opened: opened,
                                eyeOffset: eyeOffset,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 64),
                      child: Center(child: _buildFoot(l10n)),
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
                  padding: const EdgeInsets.only(right: AppSpacing.sm),
                  child: TextButton(
                    onPressed: onSkip,
                    style: TextButton.styleFrom(
                      foregroundColor: palette.mute,
                    ),
                    child: Text(l10n.onboardingSkip),
                  ),
                ),
              ),
            ),
            Positioned.fill(child: ConfettiOverlay(animation: confetti)),
          ],
        ),
      ),
    );
  }
}
