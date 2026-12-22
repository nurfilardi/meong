import 'package:material_ui/material_ui.dart';
import 'package:meong/design_system/tokens/colors.dart';
import 'package:meong/design_system/tokens/radius.dart';
import 'package:meong/design_system/tokens/spacing.dart';

/// Kartu dasar Meong dengan latar card, garis tipis, dan sudut token.
class MCard extends StatelessWidget {
  const MCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.page),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: BorderRadius.circular(AppRadius.tile),
        border: Border.all(color: palette.line),
      ),
      child: child,
    );
  }
}
