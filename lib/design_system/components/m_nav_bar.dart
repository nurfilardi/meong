import 'package:material_ui/material_ui.dart';
import 'package:meong/design_system/tokens/colors.dart';
import 'package:meong/design_system/tokens/motion.dart';
import 'package:meong/design_system/tokens/radius.dart';
import 'package:meong/design_system/tokens/spacing.dart';
import 'package:meong/l10n/generated/app_localizations.dart';

/// Navigasi bawah mengambang: File, Upload, Album, Setting.
class MNavBar extends StatelessWidget {
  const MNavBar({
    super.key,
    required this.currentIndex,
    required this.onSelect,
    required this.onAdd,
  });

  final int currentIndex;
  final ValueChanged<int> onSelect;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = context.palette;

    return Container(
      height: AppSpacing.navHeight,
      decoration: BoxDecoration(
        color: palette.nav,
        borderRadius: BorderRadius.circular(AppRadius.nav),
        border: Border.all(color: palette.line),
        boxShadow: [
          BoxShadow(
            color: palette.ink.withValues(alpha: 0.08),
            blurRadius: 30,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _NavItem(
            icon: Icons.grid_view_rounded,
            label: l10n.navFiles,
            selected: currentIndex == 0,
            onTap: () => onSelect(0),
          ),
          _AddButton(label: l10n.uploadAction, onTap: onAdd),
          _NavItem(
            icon: Icons.folder_outlined,
            label: l10n.navAlbums,
            selected: currentIndex == 1,
            onTap: () => onSelect(1),
          ),
          _NavItem(
            icon: Icons.settings_rounded,
            label: l10n.navSettings,
            selected: currentIndex == 2,
            onTap: () => onSelect(2),
          ),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(AppRadius.md),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            width: 52,
            height: 48,
            child: AnimatedScale(
              scale: selected ? 1.15 : 1,
              duration: AppMotion.fast,
              curve: AppMotion.standard,
              child: Icon(
                icon,
                size: 24,
                color: selected ? palette.ink : palette.mute,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AddButton extends StatelessWidget {
  const _AddButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Semantics(
      button: true,
      label: label,
      child: Material(
        color: palette.accent,
        borderRadius: BorderRadius.circular(AppRadius.navButton),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            width: 56,
            height: 56,
            child: Icon(Icons.add_rounded, size: 28, color: palette.onAccent),
          ),
        ),
      ),
    );
  }
}
