import 'package:excel/excel.dart';
import 'package:pines_inventory/models/inventory_summary.dart';
import 'dart:io';
import '../models/pin.dart';

class ExcelImporter {
  static Future<Map<String, dynamic>> readExcel(File file) async {
    final bytes = await file.readAsBytes();
    final excel = Excel.decodeBytes(bytes);

    final List<Pin> listaPines = [];
    InventorySummary? summary;

    for (var table in excel.tables.keys) {
      final sheet = excel.tables[table]!;
      for (var i = 1; i < sheet.rows.length; i++) {
        final row = sheet.rows[i];
        final reference = int.tryParse(row[1]?.value?.toString() ?? '0');
        final set = row[2]?.value?.toString() ?? '';
        final pin = row[3]?.value?.toString() ?? '';
        final stock = int.tryParse(row[4]?.value?.toString() ?? '0') ?? 0;
        final received = int.tryParse(row[5]?.value?.toString() ?? '0') ?? 0;
        final sold = int.tryParse(row[6]?.value?.toString() ?? '0') ?? 0;
        final price = double.tryParse(row[7]?.value?.toString() ?? '0.0') ?? 0.0;

        if (pin.toLowerCase() == "total") {
          // Guardamos resumen
          summary = InventorySummary(
            totalStock: stock,
            totalReceived: received,
            totalSold: sold,
          );
        } else if (reference != null) {
          // Guardamos pin normal
          listaPines.add(Pin(
            reference: reference,
            setName: set,
            pin: pin,
            stock: stock,
            received: received,
            sold: sold,
            price: price,
          ));
        }
      }
    }

    return {
      "pines": listaPines,
      "summary": summary,
    };
  }
}
