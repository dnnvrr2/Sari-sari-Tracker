import 'package:uuid/uuid.dart';

/// UUID utilities for globally unique syncable record IDs and deterministic
/// idempotent IDs (such as built-in categories and sale/void stock movements).
class UuidUtils {
  const UuidUtils._();

  static const Uuid _uuid = Uuid();

  /// Fixed namespace UUID for Sari-Sari Store Tracker deterministic IDs.
  static const String _namespace = '6e72a4a8-59e3-4f8b-9f16-2d67c809e5a1';

  /// Generates a random UUIDv4 string.
  static String newId() => _uuid.v4();

  /// Deterministic UUID for a built-in category so every device shares the
  /// exact same ID without duplicate seeding.
  static String builtInCategoryId(String builtInKey) {
    return _uuid.v5(_namespace, 'builtin_category:$builtInKey');
  }

  /// Deterministic UUID for the negative stock movement of a sale line.
  static String saleMovementId(String saleItemId) {
    return _uuid.v5(_namespace, 'stock_movement:sale:$saleItemId');
  }

  /// Deterministic UUID for the positive stock movement of a voided sale line.
  static String voidMovementId(String saleItemId) {
    return _uuid.v5(_namespace, 'stock_movement:void:$saleItemId');
  }
}
