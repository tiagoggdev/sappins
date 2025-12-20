import 'package:flutter/material.dart';
import 'package:pines_inventory/constants/app_images.dart';
import 'package:pines_inventory/models/inventory_summary.dart';
import 'package:pines_inventory/models/pin.dart';
import 'package:pines_inventory/pages/home/home_service.dart';

class ImportInventoryPage extends StatefulWidget {
  const ImportInventoryPage({super.key});

  @override
  State<ImportInventoryPage> createState() => _ImportInventoryPageState();
}

class _ImportInventoryPageState extends State<ImportInventoryPage> {
  final service = HomeService();
  String mensaje = "Importa tu inventario inicial en Excel";

  Future<void> importExcel() async {
    final resultImport = await service.importExcelFile();

    final List<Pin> pines = resultImport?["pines"];
    final InventorySummary? summary = resultImport?["summary"];

    if (pines != null) {
      setState(() {
        // mensaje = "Se importaron ${pines.length} pines correctamente.";
      });

      Navigator.pushNamed(
        context,
        '/fair',
        arguments: {
          'productos': pines,
          'summary': summary,
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              theme.colorScheme.primary,
              theme.colorScheme.primary.withOpacity(0.85),
              theme.colorScheme.primary.withOpacity(0.7),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Logo centrado
              Container(
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.85),
                  borderRadius: BorderRadius.circular(32),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.08),
                      blurRadius: 18,
                      offset: Offset(0, 8),
                    ),
                  ],
                ),
                padding: const EdgeInsets.all(24),
                child: Image.asset(
                  AppImages.logo,
                  height: 110,
                ),
              ),
              const SizedBox(height: 32),
              Text(
                "Hola, Aliss",
                style: TextStyle(
                  fontSize: 18, 
                  fontWeight: FontWeight.bold, 
                  color: const Color.fromARGB(255, 255, 255, 255),
                  letterSpacing: 1.5,
                  fontStyle: FontStyle.normal,
                  shadows: [
                    Shadow(
                      blurRadius: 6,
                      color: Colors.black26,
                      offset: Offset(2, 2),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 5),
              // Mensaje con glassmorphism
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.25),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: Colors.white.withOpacity(0.18),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.07),
                      blurRadius: 12,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: Text(
                  mensaje,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(height: 40),
              // Botón claymorphism
              SizedBox(
                width: 220,
                child: ElevatedButton.icon(
                  onPressed: importExcel,
                  icon: Icon(Icons.file_upload, color: theme.colorScheme.primary),
                  label: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 14.0),
                    child: Text(
                      "Importar Excel",
                      style: TextStyle(fontSize: 16, color: theme.colorScheme.primary),
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    elevation: 10,
                    shadowColor: theme.colorScheme.primary.withOpacity(0.18),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                    side: BorderSide(
                      color: theme.colorScheme.primary.withOpacity(0.18),
                      width: 1.2,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
