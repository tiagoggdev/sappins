import 'package:flutter/material.dart';
import 'package:pines_inventory/constants/app_images.dart';
import 'package:pines_inventory/models/pin.dart';
import 'package:pines_inventory/pages/fair_screen.dart';
import 'package:pines_inventory/widgets/app_scaffold.dart';

class InitFair extends StatefulWidget {
  final List<Pin> productos;

  const InitFair({super.key, required this.productos});

  @override
  State<InitFair> createState() => _InitFairState();
}

class _InitFairState extends State<InitFair> with SingleTickerProviderStateMixin {
  late List<bool> seleccionados;
  late AnimationController _animController;
  late Animation<double> _fadeInHeader;

  @override
  void initState() {
    super.initState();
    seleccionados = List<bool>.filled(widget.productos.length, true);
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeInHeader = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeIn),
    );
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  void _toggleSeleccion(int index) {
    setState(() {
      seleccionados[index] = !seleccionados[index];
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppScaffold(
      title: '¿Qué pines irán a la feria? :)',
      body: Column(
        children: [
          // FadeTransition(
          //   opacity: _fadeInHeader,
          //   child: Padding(
          //     padding: const EdgeInsets.symmetric(vertical: 16.0),
          //     child: Row(
          //       mainAxisAlignment: MainAxisAlignment.center,
          //       children: [
          //         Image.asset(AppImages.logo, height: 40),
          //         const SizedBox(width: 12),
          //         Text(
          //           '¿Qué pines irán a la feria? :)',
          //           style: theme.textTheme.titleMedium?.copyWith(
          //             fontWeight: FontWeight.bold,
          //             color: theme.colorScheme.primary,
          //             fontSize: 20,
          //           ),
          //         ),
          //       ],
          //     ),
          //   ),
          // ),
          Expanded(
            child: widget.productos.isEmpty
                ? Center(
                    child: Text(
                      'No hay productos para mostrar',
                      style: theme.textTheme.bodyMedium,
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    itemCount: widget.productos.length,
                    itemBuilder: (context, index) {
                      final pin = widget.productos[index];
                      final isSelected = seleccionados[index];
                      return Card(
                        elevation: 2,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        margin: const EdgeInsets.symmetric(vertical: 8.0),
                        child: ListTile(
                          leading: Checkbox(
                            value: isSelected,
                            activeColor: theme.colorScheme.primary,
                            onChanged: (_) => _toggleSeleccion(index),
                          ),
                          title: Text(
                            pin.pin,
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: theme.colorScheme.onBackground,
                            ),
                          ),
                          subtitle: Text(
                            'Stock: ${pin.stock}',
                            style: TextStyle(
                              color: theme.colorScheme.secondary,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: ElevatedButton.icon(
        onPressed: () {
          final seleccionadosList = <Pin>[];
          for (int i = 0; i < widget.productos.length; i++) {
            if (seleccionados[i]) seleccionadosList.add(widget.productos[i]);
          }
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => FairScreen(productos: seleccionadosList),
            ),
          );
        },
        icon: const Icon(Icons.play_arrow, color: Colors.white),
        label: const Padding(
          padding: EdgeInsets.symmetric(vertical: 14.0, horizontal: 16.0),
          child: Text('Iniciar Feria', style: TextStyle(fontSize: 16, color: Colors.white)),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: theme.colorScheme.primary,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }
}
