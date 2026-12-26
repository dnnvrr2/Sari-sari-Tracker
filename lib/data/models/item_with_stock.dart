import '../db/app_database.dart';

/// Domain view of an item paired with its live stock computed strictly from
/// `SUM(stock_movements.delta_pieces)`.
class ItemWithStock {
  const ItemWithStock({
    required this.item,
    required this.stockPieces,
    this.category,
  });

  final Item item;
  final int stockPieces;
  final Category? category;

  String get id => item.id;
  String get name => item.name;
  bool get isNegativeStock => stockPieces < 0;
  bool get isOutOfStock => stockPieces <= 0;
  bool get isLowStock => stockPieces <= item.lowStockThreshold;

  /// Effective cost per pack in centavos: uses explicit pack cost if set,
  /// otherwise falls back to `costPriceCentavos * piecesPerPack`.
  int? get effectivePackCostCentavos {
    if (!item.hasPackOption || item.piecesPerPack == null) return null;
    if (item.packCostPriceCentavos != null) return item.packCostPriceCentavos;
    if (item.costPriceCentavos != null) {
      return item.costPriceCentavos! * item.piecesPerPack!;
    }
    return null;
  }
}
