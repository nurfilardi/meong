import 'package:material_ui/material_ui.dart';
import 'package:meong/design_system/tokens/colors.dart';
import 'package:meong/design_system/tokens/radius.dart';
import 'package:meong/design_system/tokens/spacing.dart';

/// Input userhash catbox untuk sambutan.
class OnboardingUserhashField extends StatelessWidget {
  const OnboardingUserhashField({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.hint,
    required this.onSubmitted,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final String hint;
  final VoidCallback onSubmitted;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.pill),
      borderSide: BorderSide(color: palette.line),
    );

    return SizedBox(
      width: 300,
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        maxLength: 64,
        obscureText: true,
        enableSuggestions: false,
        textAlign: TextAlign.center,
        textInputAction: TextInputAction.done,
        autocorrect: false,
        cursorColor: palette.accent,
        onSubmitted: (_) => onSubmitted(),
        style: textTheme.bodyLarge?.copyWith(color: palette.ink),
        decoration: InputDecoration(
          counterText: '',
          hintText: hint,
          hintStyle: textTheme.bodyLarge?.copyWith(color: palette.mute),
          filled: true,
          fillColor: palette.card,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xl,
            vertical: AppSpacing.mlg,
          ),
          enabledBorder: border,
          focusedBorder: border.copyWith(
            borderSide: BorderSide(color: palette.accent, width: 1.5),
          ),
        ),
      ),
    );
  }
}
