import 'package:flutter_test/flutter_test.dart';
import 'package:mutual_aid_swap_app/l10n/app_localizations.dart';

void main() {
  test('all supported locales load with distinct onboarding titles', () async {
    final titles = <String>{};
    for (final locale in AppLocalizations.supportedLocales) {
      final l10n = await AppLocalizations.delegate.load(locale);
      expect(l10n.onboarding1Title, isNotEmpty);
      expect(l10n.iCanHelp, isNotEmpty);
      expect(l10n.daysLeft(1), contains('1'));
      expect(l10n.daysLeft(3), contains('3'));
      titles.add(l10n.onboarding1Title);
    }
    expect(AppLocalizations.supportedLocales.length, 4);
    expect(titles.length, 4);
  });
}
