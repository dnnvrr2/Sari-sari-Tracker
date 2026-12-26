import 'dart:convert';
import 'dart:io';

import 'package:file_selector/file_selector.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../core/utils/date_format.dart';
import '../../core/utils/money.dart';
import '../models/sale_models.dart';

/// Builds and saves RFC-4180 UTF-8 (with BOM for Excel) CSV exports of sales.
class CsvExportService {
  const CsvExportService();

  static const String utf8Bom = '\uFEFF';

  /// Generates CSV text for [sales]. Includes historical prices, costs, and
  /// per-line estimated profit where cost was recorded.
  String buildSalesCsv(List<SaleWithItems> sales) {
    final buffer = StringBuffer(utf8Bom);
    buffer.writeln(
      [
        'Sale Date',
        'Sale ID',
        'Status',
        'Item Name',
        'Unit',
        'Quantity',
        'Pieces',
        'Unit Price (PHP)',
        'Line Total (PHP)',
        'Unit Cost (PHP)',
        'Estimated Profit (PHP)',
      ].map(_escapeCsv).join(','),
    );

    for (final entry in sales) {
      final sale = entry.sale;
      final soldAt = DateTime.fromMillisecondsSinceEpoch(
        sale.soldAt,
        isUtc: true,
      );
      final dateStr = AppDateFormat.csvTimestamp(soldAt);
      final status = sale.isVoided ? 'VOIDED' : 'COMPLETED';

      for (final line in entry.items) {
        final pieces = line.quantity * line.piecesPerUnit;
        final unitPrice = _plainDecimal(line.unitPriceCentavos);
        final lineTotal = _plainDecimal(line.lineTotalCentavos);
        final unitCost = line.unitCostCentavos != null
            ? _plainDecimal(line.unitCostCentavos!)
            : '';
        final profit = (!sale.isVoided && line.lineCostCentavos != null)
            ? _plainDecimal(line.lineTotalCentavos - line.lineCostCentavos!)
            : '';

        buffer.writeln(
          [
            dateStr,
            sale.id,
            status,
            line.itemNameSnapshot,
            line.unitType,
            line.quantity.toString(),
            pieces.toString(),
            unitPrice,
            lineTotal,
            unitCost,
            profit,
          ].map(_escapeCsv).join(','),
        );
      }
    }

    return buffer.toString();
  }

  /// Saves CSV content via native save dialog on desktop, or into the app's
  /// exports directory on mobile. Returns the saved file path, or `null` if
  /// the user cancelled the save dialog.
  Future<String?> saveCsvFile({
    required String csvContent,
    required String suggestedFileName,
  }) async {
    final bytes = utf8.encode(csvContent);

    if (Platform.isWindows || Platform.isMacOS || Platform.isLinux) {
      final location = await getSaveLocation(
        suggestedName: suggestedFileName,
        acceptedTypeGroups: const [
          XTypeGroup(label: 'CSV', extensions: ['csv']),
        ],
      );
      if (location == null) return null;
      final outPath = location.path.toLowerCase().endsWith('.csv')
          ? location.path
          : '${location.path}.csv';
      final file = File(outPath);
      await file.writeAsBytes(bytes, flush: true);
      return file.path;
    }

    final docsDir = await getApplicationDocumentsDirectory();
    final exportsDir = Directory(p.join(docsDir.path, 'exports'));
    await exportsDir.create(recursive: true);
    final file = File(p.join(exportsDir.path, suggestedFileName));
    await file.writeAsBytes(bytes, flush: true);
    return file.path;
  }

  String _plainDecimal(int centavos) {
    final formatted = Money.formatForInput(centavos);
    if (!formatted.contains('.')) return '$formatted.00';
    return formatted;
  }

  String _escapeCsv(String value) {
    final needsQuotes = value.contains(',') ||
        value.contains('"') ||
        value.contains('\n') ||
        value.contains('\r');
    if (!needsQuotes) return value;
    return '"${value.replaceAll('"', '""')}"';
  }
}
