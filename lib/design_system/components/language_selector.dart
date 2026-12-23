import 'package:material_ui/material_ui.dart';
import 'package:meong/design_system/components/m_chip.dart';
import 'package:meong/design_system/tokens/spacing.dart';

/// Pilihan bahasa aplikasi (Indonesia / English).
class LanguageSelector extends StatelessWidget {
  const LanguageSelector({
    super.key,
    required this.languageCode,
    required this.onSelected,
    this.compact = false,
  });

  final String languageCode;
  final ValueChanged<String> onSelected;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      alignment: WrapAlignment.center,
      children: [
        MChip(
          label: compact ? 'ID' : 'Bahasa Indonesia',
          selected: languageCode == 'id',
          onTap: () => onSelected('id'),
        ),
        MChip(
          label: compact ? 'EN' : 'English',
          selected: languageCode == 'en',
          onTap: () => onSelected('en'),
        ),
      ],
    );
  }
}
