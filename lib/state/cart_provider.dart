import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/utils/money.dart';
import '../data/models/item_with_stock.dart';
import '../data/models/sale_models.dart';

/// Unique key for a line in the active sale cart: same item sold per piece
/// and per pack can coexist cleanly as two lines in one sale.
class CartLineKey {
  const CartLineKey({
    required this.itemId,
    required this.unitType,
  });

  final String itemId;
  final SaleUnitType unitType;

  @override
  bool operator ==(Object other) {
    return other is CartLineKey &&
        other.itemId == itemId &&
        other.unitType == unitType;
  }

  @override
  int get hashCode => Object.hash(itemId, unitType);
}

class CartLine {
  const CartLine({
    required this.itemId,
    required this.itemName,
    required this.unitType,
    required this.piecesPerUnit,
    required this.unitPriceCentavos,
    required this.quantity,
  });

  final String itemId;
  final String itemName;
  final SaleUnitType unitType;
  final int piecesPerUnit;
  final int unitPriceCentavos;
  final int quantity;

  CartLineKey get key => CartLineKey(itemId: itemId, unitType: unitType);

  int get lineTotalCentavos => unitPriceCentavos * quantity;
  int get totalPieces => piecesPerUnit * quantity;

  CartLine copyWith({
    String? itemName,
    int? piecesPerUnit,
    int? unitPriceCentavos,
    int? quantity,
  }) {
    return CartLine(
      itemId: itemId,
      itemName: itemName ?? this.itemName,
      unitType: unitType,
      piecesPerUnit: piecesPerUnit ?? this.piecesPerUnit,
      unitPriceCentavos: unitPriceCentavos ?? this.unitPriceCentavos,
      quantity: quantity ?? this.quantity,
    );
  }
}

class LastSavedSaleBanner {
  const LastSavedSaleBanner({
    required this.saleId,
    required this.totalCentavos,
  });

  final String saleId;
  final int totalCentavos;
}

class CartState {
  const CartState({
    this.lines = const <CartLine>[],
    this.cashReceivedInput = '',
    this.lastSavedSale,
  });

  final List<CartLine> lines;
  final String cashReceivedInput;
  final LastSavedSaleBanner? lastSavedSale;

  bool get isEmpty => lines.isEmpty;

  int get totalUnits => lines.fold<int>(0, (sum, l) => sum + l.quantity);

  int get totalCentavos =>
      lines.fold<int>(0, (sum, l) => sum + l.lineTotalCentavos);

  /// Parsed cash received in centavos, or `null` if the optional field is empty.
  int? get cashReceivedCentavos {
    final trimmed = cashReceivedInput.trim();
    if (trimmed.isEmpty) return null;
    return Money.parseToCentavos(trimmed);
  }

  bool get hasInvalidCashInput =>
      cashReceivedInput.trim().isNotEmpty && cashReceivedCentavos == null;

  /// Change in centavos (negative if cash is short), or `null` if cash was not entered.
  int? get changeCentavos {
    final cash = cashReceivedCentavos;
    if (cash == null) return null;
    return cash - totalCentavos;
  }

  int quantityFor(String itemId, SaleUnitType unitType) {
    for (final line in lines) {
      if (line.itemId == itemId && line.unitType == unitType) {
        return line.quantity;
      }
    }
    return 0;
  }

  int totalPiecesInCartForItem(String itemId) {
    var total = 0;
    for (final line in lines) {
      if (line.itemId == itemId) {
        total += line.totalPieces;
      }
    }
    return total;
  }

  CartState copyWith({
    List<CartLine>? lines,
    String? cashReceivedInput,
    LastSavedSaleBanner? lastSavedSale,
    bool clearLastSavedSale = false,
  }) {
    return CartState(
      lines: lines ?? this.lines,
      cashReceivedInput: cashReceivedInput ?? this.cashReceivedInput,
      lastSavedSale:
          clearLastSavedSale ? null : (lastSavedSale ?? this.lastSavedSale),
    );
  }
}

class CartNotifier extends Notifier<CartState> {
  @override
  CartState build() => const CartState();

  void addItem(ItemWithStock entry, SaleUnitType unitType) {
    final item = entry.item;
    final isPack = unitType == SaleUnitType.pack;
    if (isPack &&
        (!item.hasPackOption ||
            item.piecesPerPack == null ||
            item.packSellingPriceCentavos == null)) {
      return;
    }

    final piecesPerUnit = isPack ? item.piecesPerPack! : 1;
    final unitPrice =
        isPack ? item.packSellingPriceCentavos! : item.sellingPriceCentavos;

    final updated = List<CartLine>.from(state.lines);
    final existingIdx = updated.indexWhere(
      (l) => l.itemId == item.id && l.unitType == unitType,
    );
    if (existingIdx >= 0) {
      final current = updated[existingIdx];
      updated[existingIdx] = current.copyWith(
        itemName: item.name,
        piecesPerUnit: piecesPerUnit,
        unitPriceCentavos: unitPrice,
        quantity: current.quantity + 1,
      );
    } else {
      updated.add(
        CartLine(
          itemId: item.id,
          itemName: item.name,
          unitType: unitType,
          piecesPerUnit: piecesPerUnit,
          unitPriceCentavos: unitPrice,
          quantity: 1,
        ),
      );
    }

    state = state.copyWith(lines: updated, clearLastSavedSale: true);
  }

  void incrementLine(CartLineKey key) {
    final updated = [
      for (final line in state.lines)
        if (line.key == key) line.copyWith(quantity: line.quantity + 1) else line,
    ];
    state = state.copyWith(lines: updated);
  }

  void decrementLine(CartLineKey key) {
    final updated = <CartLine>[];
    for (final line in state.lines) {
      if (line.key == key) {
        if (line.quantity > 1) {
          updated.add(line.copyWith(quantity: line.quantity - 1));
        }
      } else {
        updated.add(line);
      }
    }
    state = state.copyWith(lines: updated);
  }

  void setCashReceivedInput(String value) {
    state = state.copyWith(cashReceivedInput: value);
  }

  void clearCart() {
    state = state.copyWith(
      lines: const <CartLine>[],
      cashReceivedInput: '',
    );
  }

  void markSaleSaved({required String saleId, required int totalCentavos}) {
    state = CartState(
      lines: const <CartLine>[],
      cashReceivedInput: '',
      lastSavedSale: LastSavedSaleBanner(
        saleId: saleId,
        totalCentavos: totalCentavos,
      ),
    );
  }

  void clearLastSavedBanner() {
    state = state.copyWith(clearLastSavedSale: true);
  }
}

final cartProvider = NotifierProvider<CartNotifier, CartState>(
  CartNotifier.new,
);
