import 'package:flutter_test/flutter_test.dart';
import 'package:mutual_aid_swap_app/core/translation_service.dart';

void main() {
  group('TranslationService guards', () {
    test('very short text is never translated', () async {
      expect(await TranslationService.translateTo('a', 'en'), isNull);
      expect(await TranslationService.translateTo(' ', 'en'), isNull);
    });

    test('non-linguistic text is never translated', () async {
      expect(await TranslationService.translateTo('12345', 'en'), isNull);
      expect(await TranslationService.translateTo('👍👍', 'tr'), isNull);
      expect(await TranslationService.translateTo('€ 25,-', 'nl'), isNull);
    });
  });
}
