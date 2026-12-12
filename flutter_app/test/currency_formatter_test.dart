import 'package:ekota_somiti/shared/helpers/currency_formatter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CurrencyFormatter', () {
    test('simple formats whole taka with symbol', () {
      expect(CurrencyFormatter.simple(500), '৳500');
      expect(CurrencyFormatter.simple(1250.4), '৳1250');
    });

    test('format and formatDecimal include taka symbol', () {
      expect(CurrencyFormatter.format(1000), contains('\u09F3'));
      expect(CurrencyFormatter.formatDecimal(1250.5), contains('\u09F3'));
    });
  });
}
