import 'package:material_ui/material_ui.dart';
import 'package:meong/features/settings/presentation/widgets/appearance_card.dart';
import 'package:meong/features/settings/presentation/widgets/settings_subpage.dart';
import 'package:meong/l10n/generated/app_localizations.dart';

class AppearanceSettingsPage extends StatelessWidget {
  const AppearanceSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SettingsSubpage(title: l10n.settingsAppearance, child: const AppearanceCard());
  }
}
