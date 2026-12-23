import 'package:meong/features/settings/domain/settings_actions.dart';
import 'package:url_launcher/url_launcher.dart';

/// Implementasi aksi pengaturan: buka tautan.
class SettingsActionsRepository implements SettingsActions {
  @override
  Future<bool> openLink(String url) async {
    try {
      final uri = Uri.tryParse(url);
      if (uri == null) return false;
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }
}
