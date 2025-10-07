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

class _ImportInventoryPageState extends State<ImportInventoryPage> with SingleTickerProviderStateMixin {
  final service = HomeService();
  String mensaje = "Importa tu inventario inicial en Excel";

  late AnimationController _animController;
  late Animation<double> _logoScale;
  late Animation<double> _fadeInText;

   @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 800),
    );

    _logoScale = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _animController, curve: Curves.elasticOut),
    );

    _fadeInText = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animController,
        curve: Interval(0.5, 1.0, curve: Curves.easeIn),
      ),
    );

    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  Future<void> importExcel() async {
    final resultImport = await service.importExcelFile();

    final List<Pin> pines = resultImport?["pines"];
    final InventorySummary? summary = resultImport?["summary"];

    if (pines != null) {
      setState(() {
        mensaje = "Se importaron ${pines.length} pines correctamente.";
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
      backgroundColor: theme.colorScheme.surface,
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ScaleTransition(
              scale: _logoScale,
              child: Image.asset(
                AppImages.logo,
                height: 300,
              ),
            ),
            SizedBox(height: 32),
            FadeTransition(
              opacity: _fadeInText,
              child: Text(
                mensaje,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: theme.colorScheme.primary,
                ),
              ),
            ),
            SizedBox(height: 40),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: importExcel,
                icon: Icon(Icons.file_upload),
                label: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 14.0),
                  child: Text(
                    "Importar Excel",
                    style: TextStyle(fontSize: 16),
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
