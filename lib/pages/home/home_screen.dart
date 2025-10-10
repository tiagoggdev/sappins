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

  late AnimationController _controller;
  late Animation<double> _logoScale;
  late Animation<double> _logoFade;
  late Animation<double> _msgFade;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _logoScale = Tween<double>(begin: 0.7, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.elasticOut),
    );
    _logoFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: const Interval(0.0, 0.5, curve: Curves.easeIn)),
    );
    _msgFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: const Interval(0.5, 1.0, curve: Curves.easeIn)),
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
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
              // Animación del logo protagonista
              ScaleTransition(
                scale: _logoScale,
                child: FadeTransition(
                  opacity: _logoFade,
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.92),
                      borderRadius: BorderRadius.circular(40),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.10),
                          blurRadius: 32,
                          offset: Offset(0, 16),
                        ),
                      ],
                    ),
                    padding: const EdgeInsets.all(32),
                    child: Image.asset(
                      AppImages.logo,
                      height: 160, // Más grande y protagonista
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 36),
              // Animación del mensaje
              FadeTransition(
                opacity: _msgFade,
                child: Container(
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
              ),
              const SizedBox(height: 44),
              // Botón claymorphism con animación de sombra al presionar
              SizedBox(
                width: 220,
                child: AnimatedBuilder(
                  animation: _controller,
                  builder: (context, child) {
                    return ElevatedButton.icon(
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
                        elevation: 12,
                        shadowColor: theme.colorScheme.primary.withOpacity(0.22),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                        side: BorderSide(
                          color: theme.colorScheme.primary.withOpacity(0.18),
                          width: 1.2,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
