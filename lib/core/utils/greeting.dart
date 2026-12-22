import 'package:meong/l10n/generated/app_localizations.dart';

/// Sapaan sesuai jam perangkat.
abstract final class Greeting {
  static String forNow(AppLocalizations l10n, {DateTime? now}) {
    final hour = (now ?? DateTime.now()).hour;
    if (hour < 11) return l10n.greetingMorning;
    if (hour < 15) return l10n.greetingAfternoon;
    if (hour < 18) return l10n.greetingEvening;
    return l10n.greetingNight;
  }
}
