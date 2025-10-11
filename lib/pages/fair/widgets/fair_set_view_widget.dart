import 'package:flutter/material.dart';
import 'package:pines_inventory/models/pin.dart';

class FairSetViewWidget extends StatefulWidget {
  final List<Pin> productos;
  final int carritoCount;
  final void Function(Pin) onAgregarAlCarrito;
  final VoidCallback onMostrarCarrito;

  const FairSetViewWidget({
    Key? key,
    required this.productos,
    required this.carritoCount,
    required this.onAgregarAlCarrito,
    required this.onMostrarCarrito,
  }) : super(key: key);

  @override
  State<FairSetViewWidget> createState() => _FairSetViewWidgetState();
}

class _FairSetViewWidgetState extends State<FairSetViewWidget> {
  late List<String> categorias;
  String? categoriaSeleccionada;

  static const Map<String, String> categoryImages = {
    'Calaverita': 'assets/sets/calaverita.png',
    'Sapitos': 'assets/sets/sapitos.png',
    'Patitos': 'assets/sets/patitos.png',
    'Pareja': 'assets/sets/pareja.png',
    'Kirbys': 'assets/sets/kirbys.png',
    'Hunter X Hunter': 'assets/sets/Hunter X Hunter.png',
    'Demon Slayer': 'assets/sets/Demon Slayer.png',
    'Noche': 'assets/sets/noche.png',
    'Jujutsu Kaisen': 'assets/sets/Jujutsu Kaisen.png',
    'Cadena': 'assets/sets/cadena.png',
    'Gatitos morado': 'assets/sets/gatitos-morados.png',
    'Chainsaw men': 'assets/sets/chainsaw-men.png',
    'Pintura': 'assets/sets/pintura.png',
    'Evangelion': 'assets/sets/Evangelion.png',
    'One Piece': 'assets/sets/one-piece.png',
    'Rick y Morty': 'assets/sets/Rick y Morty.png',
    'jiji': 'assets/sets/jiji.png',
    'Berser': 'assets/sets/berser.png',
    'Super Heroes': 'assets/sets/Super Heroes.png',
    'Pokemon': 'assets/sets/Pokemon.png',
    'Pokeletos': 'assets/sets/pokeletos.png',
    'Avatar': 'assets/sets/Avatar.png',
    'HP': 'assets/sets/HP.png',
    'Crash': 'assets/sets/Crash.png',
    'Invasor Zym': 'assets/sets/Invasor Zym.png',
    'Salud': 'assets/sets/Salud.png',
    'Simpson': 'assets/sets/Simpson.png',
    'Coraline': 'assets/sets/Coraline.png',
    'Natanael': 'assets/sets/Natanael.png',
    'Disney': 'assets/sets/Disney.png',
    'Alicia': 'assets/sets/Alicia.png',
    'Stich': 'assets/sets/Stich.png',
    'Snoopy': 'assets/sets/Snoopy.png',
    'Planeta': 'assets/sets/Planeta.png',
    'Movibles': 'assets/sets/Movibles.png',
    'Sanrio': 'assets/sets/sanrio.png',
    'Minecraft': 'assets/sets/Minecraft.png',
    'Weed': 'assets/sets/Weed.png',
    'Ghilbi': 'assets/sets/Ghilbi.png',
    'jojos': 'assets/sets/jojos.png',
    'Sailor Moon': 'assets/sets/Sailor Moon.png',
    'Bandas': 'assets/sets/Bandas.png',
    'Gato': 'assets/sets/Gato.png',
  };

  @override
  void initState() {
    super.initState();
    categorias = [
      ...{for (var pin in widget.productos) pin.setName}
    ];
  }

  List<Pin> get productosFiltrados {
    if (categoriaSeleccionada == null) return [];
    return widget.productos.where((p) => p.setName == categoriaSeleccionada).toList();
  }

  IconData iconoPorCategoria(String setName) {
    switch (setName.toLowerCase()) {
      case 'animales':
        return Icons.pets;
      case 'frases':
        return Icons.format_quote;
      case 'series':
        return Icons.tv;
      default:
        return Icons.category;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    Widget carritoIcono = Positioned(
      top: MediaQuery.of(context).size.height * 0.015,
      right: MediaQuery.of(context).size.width * 0.03,
      child: GestureDetector(
        onTap: widget.onMostrarCarrito,
        child: Stack(
          alignment: Alignment.topRight,
          children: [
            Icon(
              Icons.shopping_cart, 
              size: MediaQuery.of(context).size.width * 0.08, 
              color: Colors.deepPurple,
            ),
            if (widget.carritoCount > 0)
              CircleAvatar(
                radius: MediaQuery.of(context).size.width * 0.025,
                backgroundColor: Colors.red,
                child: Text(
                  widget.carritoCount.toString(),
                  style: TextStyle(
                    fontSize: MediaQuery.of(context).size.width * 0.03, 
                    color: Colors.white,
                  ),
                ),
              ),
          ],
        ),
      ),
    );

    if (categoriaSeleccionada == null) {
      // Vista de categorías
      return Stack(
        children: [
          GridView.builder(
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: MediaQuery.of(context).size.width > 600 ? 3 : 2,
              childAspectRatio: MediaQuery.of(context).size.width > 600 ? 1.4 : 1.6,
              crossAxisSpacing: MediaQuery.of(context).size.width * 0.03,
              mainAxisSpacing: MediaQuery.of(context).size.height * 0.015,
            ),
            itemCount: categorias.length,
            itemBuilder: (context, i) {
              final cat = categorias[i];
              final imagePath = categoryImages[cat];
              return InkWell(
                onTap: () => setState(() => categoriaSeleccionada = cat),
                borderRadius: BorderRadius.circular(16),
                child: Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      vertical: MediaQuery.of(context).size.height * 0.012,
                      horizontal: MediaQuery.of(context).size.width * 0.02,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (imagePath != null)
                          Image.asset(
                            imagePath,
                            height: MediaQuery.of(context).size.height * 0.05,
                            fit: BoxFit.contain,
                          )
                        else
                          Icon(
                            iconoPorCategoria(cat),
                            size: MediaQuery.of(context).size.width * 0.08,
                            color: theme.colorScheme.primary,
                          ),
                        SizedBox(height: MediaQuery.of(context).size.height * 0.01),
                        Text(
                          cat,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            fontSize: MediaQuery.of(context).size.width * 0.035,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
          carritoIcono,
        ],
      );
    } else {
      // Vista de pines filtrados
      return Stack(
        children: [
          Column(
            children: [
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back),
                    onPressed: () => setState(() => categoriaSeleccionada = null),
                    tooltip: 'Volver a categorías',
                  ),
                  Text(
                    categoriaSeleccionada!,
                    style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Expanded(
                child: GridView.builder(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: MediaQuery.of(context).size.width > 600 ? 3 : 2,
                    childAspectRatio: MediaQuery.of(context).size.width > 600 ? 1.1 : 1.3,
                    crossAxisSpacing: MediaQuery.of(context).size.width * 0.03,
                    mainAxisSpacing: MediaQuery.of(context).size.height * 0.015,
                  ),
                  itemCount: productosFiltrados.length,
                  itemBuilder: (context, i) {
                    final pin = productosFiltrados[i];
                    return Card(
                      elevation: 6,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                      color: Colors.white,
                      shadowColor: theme.colorScheme.primary.withOpacity(0.10),
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          vertical: MediaQuery.of(context).size.height * 0.015,
                          horizontal: MediaQuery.of(context).size.width * 0.025,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Nombre del pin
                            Text(
                              pin.pin,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                fontSize: MediaQuery.of(context).size.width * 0.04,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            SizedBox(height: MediaQuery.of(context).size.height * 0.007),
                            // Precio y stock
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  '\$${pin.price.toStringAsFixed(0)}',
                                  style: theme.textTheme.bodyLarge?.copyWith(
                                    color: theme.colorScheme.primary,
                                    fontWeight: FontWeight.bold,
                                    fontSize: MediaQuery.of(context).size.width * 0.035,
                                  ),
                                ),
                                Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: MediaQuery.of(context).size.width * 0.02,
                                    vertical: MediaQuery.of(context).size.height * 0.002,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.grey.shade200,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    'Stock: ${pin.stock}',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      fontSize: MediaQuery.of(context).size.width * 0.03,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const Spacer(),
                            // Botón agregar al carrito
                            Align(
                              alignment: Alignment.bottomRight,
                              child: ElevatedButton(
                                onPressed: pin.stock > 0 ? () => widget.onAgregarAlCarrito(pin) : null,
                                style: ElevatedButton.styleFrom(
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                  backgroundColor: theme.colorScheme.primary,
                                  padding: EdgeInsets.symmetric(
                                    horizontal: MediaQuery.of(context).size.width * 0.03,
                                    vertical: MediaQuery.of(context).size.height * 0.007,
                                  ),
                                ),
                                child: Icon(
                                  Icons.add_shopping_cart, 
                                  color: Colors.white, 
                                  size: MediaQuery.of(context).size.width * 0.05,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
          carritoIcono,
        ],
      );
    }
  }
}
