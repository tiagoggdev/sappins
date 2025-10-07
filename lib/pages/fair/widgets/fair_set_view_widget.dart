import 'package:flutter/material.dart';
import 'package:pines_inventory/models/pin.dart';

class FairSetViewWidget extends StatefulWidget {
  final List<Pin> productos;
  final void Function(Pin) onVender;

  const FairSetViewWidget({
    Key? key,
    required this.productos,
    required this.onVender,
  }) : super(key: key);

  @override
  State<FairSetViewWidget> createState() => _FairSetViewWidgetState();
}

class _FairSetViewWidgetState extends State<FairSetViewWidget> {
  late List<String> categorias;
  String categoriaSeleccionada = 'Todos';

  @override
  void initState() {
    super.initState();
    categorias = ['Todos', ...{
      for (var pin in widget.productos) pin.setName
    }];
  }

  List<Pin> get productosFiltrados {
    if (categoriaSeleccionada == 'Todos') return widget.productos;
    return widget.productos.where((p) => p.setName == categoriaSeleccionada).toList();
  }

  IconData iconoPorCategoria(String setName) {
    // Puedes personalizar los iconos por set/categoría
    switch (setName.toLowerCase()) {
      case 'animales':
        return Icons.pets;
      case 'frases':
        return Icons.format_quote;
      case 'series':
        return Icons.tv;
      default:
        return Icons.star;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Scroll horizontal de categorías
        SizedBox(
          height: 48,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: categorias.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, i) {
              final cat = categorias[i];
              final selected = cat == categoriaSeleccionada;
              return ChoiceChip(
                label: Text(cat),
                selected: selected,
                onSelected: (_) {
                  setState(() => categoriaSeleccionada = cat);
                },
                selectedColor: theme.colorScheme.primary,
                labelStyle: TextStyle(
                  color: selected ? Colors.white : theme.colorScheme.primary,
                  fontWeight: FontWeight.bold,
                ),
                backgroundColor: theme.colorScheme.surface,
              );
            },
          ),
        ),
        const SizedBox(height: 16),
        // Grid de pines filtrados
        Expanded(
          child: GridView.builder(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 0.95,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
            ),
            itemCount: productosFiltrados.length,
            itemBuilder: (context, i) {
              final pin = productosFiltrados[i];
              return Card(
                elevation: 3,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Icon(
                        iconoPorCategoria(pin.setName),
                        size: 40,
                        color: theme.colorScheme.primary,
                      ),
                      Text(
                        pin.pin,
                        style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        '\$${pin.price.toStringAsFixed(0)}',
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: theme.colorScheme.secondary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'Stock: ${pin.stock}',
                        style: theme.textTheme.bodySmall,
                      ),
                      ElevatedButton(
                        onPressed: pin.stock > 0 ? () => widget.onVender(pin) : null,
                        style: ElevatedButton.styleFrom(
                          shape: const CircleBorder(),
                          backgroundColor: theme.colorScheme.primary,
                          padding: const EdgeInsets.all(8),
                        ),
                        child: const Icon(Icons.add, color: Colors.white),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
