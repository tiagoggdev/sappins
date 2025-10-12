import 'dart:io';
import 'package:excel/excel.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:pines_inventory/models/inventory_summary.dart';
import 'package:pines_inventory/models/pin.dart';
import 'package:share_plus/share_plus.dart';

/** 
Future<void> generarExcelInventario(List<Pin> productos, double gananciaTotal) async {
  final excel = Excel.createExcel();
  final Sheet sheet = excel['Inventario'];

  // Encabezados
  sheet.cell(CellIndex.indexByString('A1')).value = TextCellValue('Nombre');
  sheet.cell(CellIndex.indexByString('B1')).value = TextCellValue('Cantidad');
  sheet.cell(CellIndex.indexByString('C1')).value = TextCellValue('Precio unitario');
  sheet.cell(CellIndex.indexByString('D1')).value = TextCellValue('Ganancia total producto');

  // Estilo opcional
  final headerStyle = CellStyle(
    bold: true,
    fontFamily: getFontFamily(FontFamily.Calibri),
  );

  for (var col = 0; col < 4; col++) {
    sheet
        .cell(CellIndex.indexByColumnRow(columnIndex: col, rowIndex: 0))
        .cellStyle = headerStyle;
  }

  // Datos
  for (int i = 0; i < productos.length; i++) {
    final producto = productos[i];
    final row = i + 1;

    sheet.cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: row)).value = TextCellValue(producto.pin);
    sheet.cell(CellIndex.indexByColumnRow(columnIndex: 1, rowIndex: row)).value = IntCellValue(producto.stock);
    // sheet.cell(CellIndex.indexByColumnRow(columnIndex: 2, rowIndex: row)).value = DoubleCellValue(producto.price);
  }

  // Ganancia total
  final ultimaFila = productos.length + 2;
  sheet.cell(CellIndex.indexByString('C$ultimaFila')).value = TextCellValue('Ganancia total:');
  sheet.cell(CellIndex.indexByString('D$ultimaFila')).value = DoubleCellValue(gananciaTotal);

  // Guardar archivo
  final status = await Permission.manageExternalStorage.request();
  if (!status.isGranted) {
    print('Permiso de almacenamiento no concedido');
    return;
  }

  // Define la ruta a la carpeta de descargas
  final directory = Directory('/storage/emulated/0/Download');
  if (!(await directory.exists())) {
    await directory.create(recursive: true);
  }

  // Guarda el archivo
  final path = '${directory.path}/reporte_inventario2.xlsx';
  final file = File(path);
  await file.writeAsBytes(excel.encode()!);

  final params = ShareParams(
    text: 'Inventario Sapins',
    files: [XFile(path)], 
    );

    final result = await SharePlus.instance.share(params);

    if (result.status == ShareResultStatus.success) {
      print('Inventario compartido!');
  }
}
*/

Future<void> generarExcelInventario(List<Pin> productos, double gananciaTotal, InventorySummary? summary) async {
  final excel = Excel.createExcel();
  final Sheet sheet = excel['Inventario'];

  // Descuentos que quieres mostrar
  final descuentos = [0.1, 0.2, 0.3, 0.4, 0.5, 0.6, 0.9, 1.0];
  final descuentoLabels = descuentos.map((d) => '${(d * 100).toInt()}%').toList();

  // Encabezados
  final headers = [
    'Referencia', 'Set', 'Pin', 'Cantidad', 'Recibido', 'Vendido', 'Precio', ...descuentoLabels
  ];

  for (var col = 0; col < headers.length; col++) {
    sheet
        .cell(CellIndex.indexByColumnRow(columnIndex: col, rowIndex: 0))
        .value = TextCellValue(headers[col]);
    sheet
        .cell(CellIndex.indexByColumnRow(columnIndex: col, rowIndex: 0))
        .cellStyle = CellStyle(
      bold: true,
      fontFamily: getFontFamily(FontFamily.Calibri),
    );
  }

  int totalRecibido = 0;
  int totalVendido = 0;

  // Datos
  for (int i = 0; i < productos.length; i++) {
    final producto = productos[i];
    final row = i + 1;

    sheet.cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: row)).value = IntCellValue(producto.reference ?? 0);
    sheet.cell(CellIndex.indexByColumnRow(columnIndex: 1, rowIndex: row)).value = TextCellValue(producto.setName);
    sheet.cell(CellIndex.indexByColumnRow(columnIndex: 2, rowIndex: row)).value = TextCellValue(producto.pin);
    sheet.cell(CellIndex.indexByColumnRow(columnIndex: 3, rowIndex: row)).value = IntCellValue(producto.stock);
    sheet.cell(CellIndex.indexByColumnRow(columnIndex: 4, rowIndex: row)).value = IntCellValue(producto.received);
    sheet.cell(CellIndex.indexByColumnRow(columnIndex: 5, rowIndex: row)).value = IntCellValue(producto.sold);
    sheet.cell(CellIndex.indexByColumnRow(columnIndex: 6, rowIndex: row)).value = DoubleCellValue(producto.price);

    totalRecibido += producto.received;
    totalVendido += producto.sold;

    // Escribe las ventas por descuento
    for (var j = 0; j < descuentos.length; j++) {
      final desc = descuentos[j];
      final cantidadVendida = producto.soldByDiscount[desc] ?? 0;
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: 7 + j, rowIndex: row)).value = IntCellValue(cantidadVendida);
    }
  }

  // Calcular stock total
  final totalStock = totalRecibido - totalVendido;

  // Fila resumen de inventario
  final filaResumen = productos.length + 1;
  sheet.cell(CellIndex.indexByColumnRow(columnIndex: 2, rowIndex: filaResumen)).value = TextCellValue('Total');
  sheet.cell(CellIndex.indexByColumnRow(columnIndex: 3, rowIndex: filaResumen)).value = IntCellValue(totalStock);
  sheet.cell(CellIndex.indexByColumnRow(columnIndex: 4, rowIndex: filaResumen)).value = IntCellValue(totalRecibido);
  sheet.cell(CellIndex.indexByColumnRow(columnIndex: 5, rowIndex: filaResumen)).value = IntCellValue(totalVendido);

  // Ganancia total
  final filaGanancia = productos.length + 3;
  sheet.cell(CellIndex.indexByString('C$filaGanancia')).value = TextCellValue('Ganancia total:');
  sheet.cell(CellIndex.indexByString('D$filaGanancia')).value = DoubleCellValue(gananciaTotal);

  // Resumen de ventas por descuento
  final filaInicioDescuentos = productos.length + 5;
  sheet.cell(CellIndex.indexByString('C$filaInicioDescuentos')).value = TextCellValue('RESUMEN DE VENTAS POR DESCUENTO:');
  sheet.cell(CellIndex.indexByString('C$filaInicioDescuentos')).cellStyle = CellStyle(
    bold: true,
    fontFamily: getFontFamily(FontFamily.Calibri),
  );

  // Calcular totales por descuento
  final totalesPorDescuento = <double, int>{};
  for (var descuento in descuentos) {
    totalesPorDescuento[descuento] = 0;
  }

  // Sumar todas las ventas por descuento
  for (var producto in productos) {
    for (var descuento in descuentos) {
      final cantidadVendida = producto.soldByDiscount[descuento] ?? 0;
      totalesPorDescuento[descuento] = (totalesPorDescuento[descuento] ?? 0) + cantidadVendida;
    }
  }

  // Mostrar totales por descuento
  int filaActual = filaInicioDescuentos + 1;
  for (var descuento in descuentos) {
    final totalVendido = totalesPorDescuento[descuento] ?? 0;
    if (totalVendido > 0) {
      sheet.cell(CellIndex.indexByString('C$filaActual')).value = TextCellValue('Pines vendidos al ${(descuento * 100).toInt()}%:');
      sheet.cell(CellIndex.indexByString('D$filaActual')).value = IntCellValue(totalVendido);
      filaActual++;
    }
  }

  // Guardar archivo (igual que antes)
  final status = await Permission.manageExternalStorage.request();
  if (!status.isGranted) {
    print('Permiso de almacenamiento no concedido');
    return;
  }

  final directory = Directory('/storage/emulated/0/Download');
  if (!(await directory.exists())) {
    await directory.create(recursive: true);
  }

  final path = '${directory.path}/reporte_inventario2.xlsx';
  final file = File(path);
  await file.writeAsBytes(excel.encode()!);

  final params = ShareParams(
    text: 'Inventario Sapins',
    files: [XFile(path)],
  );

  final result = await SharePlus.instance.share(params);

  if (result.status == ShareResultStatus.success) {
    print('Inventario compartido!');
  }
}
