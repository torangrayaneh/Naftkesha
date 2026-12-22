import 'package:flutter_test/flutter_test.dart';
import 'package:naftkesha/core/formatters/app_formatters.dart';

void main() {
  group('AppFormatters Rial', () {
    test('formats Rial with Persian digits and three-digit separators', () {
      expect(AppFormatters.rial(12500000), '۱۲٬۵۰۰٬۰۰۰');
    });

    test('parses Persian and Arabic digits with separators', () {
      expect(AppFormatters.parseRial('۱۲٬۵۰۰٬۰۰۰'), 12500000);
      expect(AppFormatters.parseRial('١٢,٥٠٠,٠٠٠'), 12500000);
    });
  });
}
