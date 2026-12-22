import 'package:material_ui/material_ui.dart';
import 'package:meong/design_system/components/m_card.dart';
import 'package:meong/design_system/tokens/spacing.dart';

/// Kartu bagian pengaturan dengan judul kecil.
class SettingsCard extends StatelessWidget {
  const SettingsCard({
    super.key,
    required this.title,
    required this.child,
  });

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.labelMedium),
        const SizedBox(height: AppSpacing.sm),
        MCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [child],
          ),
        ),
      ],
    );
  }
}
