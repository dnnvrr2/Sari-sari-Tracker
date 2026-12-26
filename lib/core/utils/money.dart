/// Currency formatting and exact parsing helpers.
///
/// All monetary values in the app are stored as whole centavos (integers)
/// so floating-point rounding errors can never occur (e.g., ₱12.50 = 1250).
class Money {
  const Money._();

  static const String pesoSign = '₱';

  /// Formats integer centavos as a Philippine Peso string, e.g. `₱1,250.50`.
  static String format(int centavos) {
    final isNegative = centavos < 0;
    final abs = centavos.abs();
    final pesos = abs ~/ 100;
    final cents = abs % 100;
    final pesosStr = _addThousandsSeparators(pesos.toString());
    final centsStr = cents.toString().padLeft(2, '0');
    return '${isNegative ? '-' : ''}$pesoSign$pesosStr.$centsStr';
  }

  /// Formats integer centavos for editable numeric fields, e.g. `12.50` or `25`.
  static String formatForInput(int centavos) {
    final isNegative = centavos < 0;
    final abs = centavos.abs();
    final pesos = abs ~/ 100;
    final cents = abs % 100;
    final prefix = isNegative ? '-' : '';
    if (cents == 0) {
      return '$prefix$pesos';
    }
    return '$prefix$pesos.${cents.toString().padLeft(2, '0')}';
  }

  /// Parses a user-entered peso amount into exact non-negative centavos.
  ///
  /// Accepts optional leading `₱`, commas, and up to 2 decimal digits.
  /// Returns `null` if the string is empty, negative, or invalid.
  static int? parseToCentavos(String raw) {
    var cleaned = raw.trim();
    if (cleaned.isEmpty) return null;

    if (cleaned.startsWith(pesoSign)) {
      cleaned = cleaned.substring(pesoSign.length).trim();
    }
    cleaned = cleaned.replaceAll(',', '').replaceAll(' ', '');
    if (cleaned.isEmpty) return null;

    // Disallow negative signs or non-numeric characters other than a single dot.
    final validPattern = RegExp(r'^\d*(\.\d{0,2})?$');
    if (!validPattern.hasMatch(cleaned) || cleaned == '.') {
      return null;
    }

    final parts = cleaned.split('.');
    final pesosPart = parts[0].isEmpty ? '0' : parts[0];
    final centsPart = parts.length > 1 ? parts[1].padRight(2, '0') : '00';

    final pesos = int.tryParse(pesosPart);
    final cents = int.tryParse(centsPart);
    if (pesos == null || cents == null) return null;

    // Guard against overflow for unreasonably huge numbers (> 999,999,999 pesos).
    if (pesos > 999999999) return null;

    return pesos * 100 + cents;
  }

  static String _addThousandsSeparators(String digits) {
    if (digits.length <= 3) return digits;
    final buffer = StringBuffer();
    final firstGroup = digits.length % 3;
    var index = 0;
    if (firstGroup > 0) {
      buffer.write(digits.substring(0, firstGroup));
      index = firstGroup;
      if (index < digits.length) buffer.write(',');
    }
    while (index < digits.length) {
      buffer.write(digits.substring(index, index + 3));
      index += 3;
      if (index < digits.length) buffer.write(',');
    }
    return buffer.toString();
  }
}
