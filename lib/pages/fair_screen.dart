// lib/pages/fair_screen.dart
import 'package:flutter/material.dart';
import 'package:pines_inventory/constants/app_images.dart';
import 'package:pines_inventory/models/inventory_summary.dart';
import 'package:pines_inventory/models/pin.dart';
import 'package:pines_inventory/helpers/excel_service.dart';
import 'package:pines_inventory/pages/fair/widgets/fair_set_view_widget.dart';
import 'package:pines_inventory/widgets/app_scaffold.dart';

class FairScreen extends StatefulWidget {
  final List<Pin> productos;
  final InventorySummary? summary;

  const FairScreen({super.key, required this.productos, this.summary});

  @override
  State<FairScreen> createState() => _FairScreenState();
}

class _FairScreenState extends State<FairScreen> {
  late List<Pin> _productos;
  Pin? _productoSeleccionado;
  double gananciaTotal = 0.0;

  @override
  void initState() {
    super.initState();
    _productos = widget.productos;
    if (_productos.isNotEmpty) _productoSeleccionado = _productos.first;
  }

  void _venderProducto() {
    if (_productoSeleccionado == null) return;
    setState(() {
      if (_productoSeleccionado!.stock > 0) {
        _productoSeleccionado!.stock--;
        _productoSeleccionado!.sold++;
        gananciaTotal += _productoSeleccionado!.price;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Vendiste ${_productoSeleccionado!.pin} por \$${_productoSeleccionado!.price.toStringAsFixed(2)}',
            ),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${_productoSeleccionado!.pin} está agotado')),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppScaffold(
      title: 'Selecciona y Vende',
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 24),
            Expanded(
              child: FairSetViewWidget(
                productos: _productos,
                onVender: (pin) {
                  setState(() {
                    _productoSeleccionado = pin;
                  });
                  _venderProducto();
                },
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () async {
                await generarExcelInventario(_productos, gananciaTotal, widget.summary);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Reporte guardado en Descargas')),
                );
              },
              icon: const Icon(Icons.file_download),
              label: const Padding(
                padding: EdgeInsets.symmetric(vertical: 14.0), child: Text('Finalizar Feria', style: TextStyle(fontSize: 16)),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: theme.colorScheme.secondary,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                padding: const EdgeInsets.symmetric(horizontal: 20),
              ),
            ),
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Ganancias Totales', style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold)),
                    Text('\$${gananciaTotal.toStringAsFixed(2)}', style: theme.textTheme.bodyLarge?.copyWith(
                      color: theme.colorScheme.primary, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
