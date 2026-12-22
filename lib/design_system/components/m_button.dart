import 'package:material_ui/material_ui.dart';
import 'package:meong/design_system/tokens/colors.dart';
import 'package:meong/design_system/tokens/motion.dart';
import 'package:meong/design_system/tokens/radius.dart';
import 'package:meong/design_system/tokens/spacing.dart';
import 'package:meong/design_system/tokens/typography.dart';

enum MButtonVariant { primary, ghost, danger }

/// Tombol utama Meong. Tanpa elevasi/glow, radius dan warna dari token.
class MButton extends StatelessWidget {
  const MButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.variant = MButtonVariant.primary,
    this.expanded = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final MButtonVariant variant;
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final (Color bg, Color fg, Color? border) = switch (variant) {
      MButtonVariant.primary => (palette.accent, palette.onAccent, null),
      MButtonVariant.ghost => (Colors.transparent, palette.ink, palette.line),
      MButtonVariant.danger => (palette.coral, palette.onAccent, null),
    };
    final enabled = onPressed != null;

    final content = AnimatedOpacity(
      duration: AppMotion.fast,
      opacity: enabled ? 1 : 0.45,
      child: Container(
        height: 52,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: border == null ? null : Border.all(color: border),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: expanded ? MainAxisSize.max : MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 20, color: fg),
              const SizedBox(width: AppSpacing.sm),
            ],
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.labelLarge.copyWith(color: fg),
            ),
          ],
        ),
      ),
    );

    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(AppRadius.md),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          splashColor: fg.withValues(alpha: 0.08),
          highlightColor: fg.withValues(alpha: 0.04),
          child: expanded
              ? SizedBox(width: double.infinity, child: content)
              : content,
        ),
      ),
    );
  }
}
