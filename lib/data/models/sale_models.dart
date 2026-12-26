import '../db/app_database.dart';

enum SaleUnitType {
  piece('piece'),
  pack('pack');

  const SaleUnitType(this.dbValue);
  final String dbValue;

  static SaleUnitType fromDb(String value) {
    return value == 'pack' ? SaleUnitType.pack : SaleUnitType.piece;
  }
}

class SaleLineInput {
  const SaleLineInput({
    required this.itemId,
    required this.unitType,
    required this.quantity,
  });

  final String itemId;
  final SaleUnitType unitType;
  final int quantity;
}

class SaleWithItems {
  const SaleWithItems({
    required this.sale,
    required this.items,
  });

  final Sale sale;
  final List<SaleItem> items;

  int get totalUnitsSold =>
      items.fold<int>(0, (sum, line) => sum + line.quantity);

  int get totalPiecesSold => items.fold<int>(
        0,
        (sum, line) => sum + (line.quantity * line.piecesPerUnit),
      );
}
