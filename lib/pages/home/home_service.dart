import 'dart:io';
import 'dart:math';
import 'package:file_picker/file_picker.dart';
import 'package:pines_inventory/helpers/db_helper.dart';
import 'package:pines_inventory/helpers/excel_importer.dart';
import 'package:pines_inventory/models/inventory_summary.dart';
import 'package:pines_inventory/models/pin.dart';

class HomeService {
  Future<Map<String, dynamic>?> importExcelFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['xlsx'],
    );

    if (result == null) return null;

    final file = File(result.files.single.path!);

    
    final resultExcel = await ExcelImporter.readExcel(file);

    final List<Pin> pines = resultExcel["pines"];
    final InventorySummary? summary = resultExcel["summary"];

    await DBHelper.cleanBd();
    await DBHelper.insertPines(pines);

    return {
      "pines": pines,
      "summary": summary
    };
  }
}
