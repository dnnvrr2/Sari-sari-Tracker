import 'package:flutter_test/flutter_test.dart';
import 'package:sari_sari_tracker/core/utils/money.dart';

void main() {
  group('Money.format', () {
    test('formats centavos accurately with peso sign and thousands separators', () {
      expect(Money.format(0), '₱0.00');
      expect(Money.format(5), '₱0.05');
      expect(Money.format(50), '₱0.50');
      expect(Money.format(1250), '₱12.50');
      expect(Money.format(100000), '₱1,000.00');
      expect(Money.format(1234567), '₱12,345.67');
      expect(Money.format(-525), '-₱5.25');
    });

    test('formats editable input cleanly', () {
      expect(Money.formatForInput(2500), '25');
      expect(Money.formatForInput(1250), '12.50');
      expect(Money.formatForInput(5), '0.05');
    });
  });

  group('Money.parseToCentavos', () {
    test('parses valid peso amounts without floating-point rounding bugs', () {
      expect(Money.parseToCentavos('0'), 0);
      expect(Money.parseToCentavos('19.99'), 1999);
      expect(Money.parseToCentavos('0.29'), 29);
      expect(Money.parseToCentavos('1.15'), 115);
      expect(Money.parseToCentavos('₱1,250.5'), 125050);
      expect(Money.parseToCentavos('.75'), 75);
      expect(Money.parseToCentavos('12.'), 1200);
      expect(Money.parseToCentavos('  500  '), 50000);
    });

    test('rejects invalid, negative, or >2 decimal inputs', () {
      expect(Money.parseToCentavos(''), isNull);
      expect(Money.parseToCentavos('   '), isNull);
      expect(Money.parseToCentavos('.'), isNull);
      expect(Money.parseToCentavos('-5.00'), isNull);
      expect(Money.parseToCentavos('1.234'), isNull);
      expect(Money.parseToCentavos('12.3.4'), isNull);
      expect(Money.parseToCentavos('abc'), isNull);
    });
  });
}
