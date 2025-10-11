// lib/pages/fair_screen.dart
import 'package:flutter/material.dart';
import 'package:pines_inventory/models/inventory_summary.dart';
import 'package:pines_inventory/models/pin.dart';
import 'package:pines_inventory/helpers/excel_service.dart';
import 'package:pines_inventory/pages/fair/widgets/fair_set_view_widget.dart';
import 'package:pines_inventory/widgets/app_scaffold.dart';
import 'package:pines_inventory/widgets/cute_frog_message_widget.dart';
import 'package:pines_inventory/services/motivational_service.dart';
import 'dart:async';

class FairScreen extends StatefulWidget {
  final List<Pin> productos;
  final InventorySummary? summary;

  const FairScreen({super.key, required this.productos, this.summary});

  @override
  State<FairScreen> createState() => _FairScreenState();
}

class _FairScreenState extends State<FairScreen> {
  late List<Pin> _productos;
  Map<Pin, int> carrito = {}; // Cambia a Map<Pin, int>
  double gananciaTotal = 0.0;
  double descuento = 0.0; // porcentaje (ej: 0.1 para 10%)
  
  // Variables para mensajes motivadores
  Timer? _motivationalTimer;
  bool _showMotivationalMessage = false;
  Map<String, String>? _currentMessage;

  @override
  void initState() {
    super.initState();
    _productos = widget.productos;
    _startMotivationalMessages();
  }

  @override
  void dispose() {
    _motivationalTimer?.cancel();
    super.dispose();
  }

  void _startMotivationalMessages() {
    // Mostrar mensajes motivacionales cada 5 minutos
    _motivationalTimer = Timer.periodic(const Duration(minutes: 5), (timer) {
      if (mounted) {
        _showRandomMessage();
      }
    });
    
    // Mostrar mensaje inicial después de 3 minutos
    Timer(const Duration(minutes: 3), () {
      if (mounted) {
        _showRandomMessage();
      }
    });
  }

  void _showRandomMessage() {
    if (mounted) {
      setState(() {
        _currentMessage = MotivationalService.getRandomMessage();
        _showMotivationalMessage = true;
      });
    }
  }

  void _hideMotivationalMessage() {
    if (mounted) {
      setState(() {
        _showMotivationalMessage = false;
        _currentMessage = null;
      });
    }
  }

  void agregarAlCarrito(Pin pin) {
    setState(() {
      final cantidadActual = carrito[pin] ?? 0;
      if (cantidadActual < pin.stock) {
        carrito[pin] = cantidadActual + 1;
      } else {
        mostrarSnackBar(context, 'No hay suficiente stock para agregar más de este pin', icon: Icons.error, color: Colors.red);
      }
    });
  }

  void quitarDelCarrito(Pin pin) {
    setState(() {
      final cantidadActual = carrito[pin] ?? 0;
      if (cantidadActual > 1) {
        carrito[pin] = cantidadActual - 1;
      } else {
        carrito.remove(pin);
      }
    });
  }

  double get totalCarrito {
    return carrito.entries.fold(0.0, (sum, entry) => sum + entry.key.price * entry.value);
  }

  double get totalConDescuento {
    return totalCarrito * (1 - descuento);
  }

  void setDescuento(double value) {
    setState(() {
      descuento = value;
    });
  }

  void venderCarrito() {
  setState(() {
    carrito.forEach((pin, cantidad) {
      if (pin.stock >= cantidad) {
        pin.stock -= cantidad;
        pin.sold += cantidad;
        // Guarda la venta por descuento
        final descuentoActual = descuento; // El descuento aplicado en esta venta
        pin.soldByDiscount[descuentoActual] = (pin.soldByDiscount[descuentoActual] ?? 0) + cantidad;
      }
    });
    gananciaTotal += totalConDescuento;
    carrito.clear();
    descuento = 0.0;
  });
  mostrarSnackBar(context, 'Venta realizada', icon: Icons.check_circle, color: Colors.green);
}

  void mostrarCarrito(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true, // Permite que el modal use más espacio
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 16.0,
                right: 16.0,
                top: 16.0,
                bottom: MediaQuery.of(context).viewInsets.bottom + 16.0,
              ),
              child: SizedBox(
                height: MediaQuery.of(context).size.height * 0.6, // Altura adaptable
                child: Column(
                  children: [
                    Text('Carrito de compras', style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 12),
                    Expanded(
                      child: carrito.isEmpty
                          ? const Center(child: Text('El carrito está vacío'))
                          : ListView.builder(
                              itemCount: carrito.length,
                              itemBuilder: (context, idx) {
                                final pin = carrito.keys.elementAt(idx);
                                final cantidad = carrito[pin]!;
                                return ListTile(
                                  title: Text(pin.pin),
                                  subtitle: Text('\$${pin.price} x $cantidad'),
                                  trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(
                                        icon: const Icon(Icons.remove_circle, color: Colors.red),
                                        onPressed: () {
                                          quitarDelCarrito(pin);
                                          setModalState(() {});
                                        },
                                      ),
                                      Text('$cantidad'),
                                      IconButton(
                                        icon: const Icon(Icons.add_circle, color: Colors.green),
                                        onPressed: () {
                                          final cantidadActual = carrito[pin] ?? 0;
                                          if (cantidadActual < pin.stock) {
                                            agregarAlCarrito(pin);
                                            setModalState(() {});
                                          } else {
                                            mostrarSnackBar(context, 'No hay suficiente stock para agregar más de este pin', icon: Icons.error, color: Colors.red);
                                          }
                                        },
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                    ),
                    if (carrito.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text('Descuento:', style: Theme.of(context).textTheme.bodyMedium),
                      Wrap(
                        spacing: 8,
                        children: [
                          for (var percent in [0.0, 0.1, 0.2, 0.3, 0.5, 0.6, 0.7, 0.8, 0.9, 1.0])
                            ChoiceChip(
                              label: Text('${(percent * 100).toInt()}%'),
                              selected: descuento == percent,
                              onSelected: (_) {
                                setModalState(() {
                                  setDescuento(percent);
                                });
                              },
                            ),

                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Total: \$${totalCarrito.toStringAsFixed(2)}',
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                      Text(
                        'Total con descuento: \$${totalConDescuento.toStringAsFixed(2)}',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(color: Colors.green),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () {
                            venderCarrito();
                            Navigator.pop(context);
                          },
                          icon: const Icon(Icons.check),
                          label: const Text('Vender todo'),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void mostrarSnackBar(BuildContext context, String mensaje, {IconData? icon, Color? color}) {
    final theme = Theme.of(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            if (icon != null)
              Icon(icon, color: color ?? theme.colorScheme.primary, size: 24),
            if (icon != null)
              const SizedBox(width: 12),
            Expanded(
              child: Text(
                mensaje,
                style: TextStyle(
                  color: color ?? theme.colorScheme.primary,
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: Colors.white.withOpacity(0.95),
        behavior: SnackBarBehavior.floating,
        elevation: 10,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: (color ?? theme.colorScheme.primary).withOpacity(0.18),
            width: 1.2,
          ),
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<bool> _onWillPop() async {
    // Si no hay progreso (carrito vacío y no hay ganancia), permitir salir sin confirmación
    if (carrito.isEmpty && gananciaTotal == 0.0) {
      return true;
    }
    
    // Si hay progreso, mostrar diálogo de confirmación
    return await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('¿Estás segura de ir atrás?'),
        content: const Text('Perderás todo el progreso de la feria. ¿Deseas continuar?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(
              foregroundColor: Colors.red,
            ),
            child: const Text('Sí, salir'),
          ),
        ],
      ),
    ) ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) async {
        if (!didPop) {
          final shouldPop = await _onWillPop();
          if (shouldPop && context.mounted) {
            Navigator.of(context).pop();
          }
        }
      },
      child: AppScaffold(
        title: 'Selecciona y Vende',
        body: Stack(
        children: [
          // Fondo degradado suave
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  theme.colorScheme.primary.withOpacity(0.12),
                  theme.colorScheme.secondary.withOpacity(0.10),
                  Colors.white,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
          Column(
            children: [
              Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: MediaQuery.of(context).size.width * 0.04,
                    vertical: MediaQuery.of(context).size.height * 0.01,
                  ),
                  child: FairSetViewWidget(
                    productos: _productos,
                    carritoCount: carrito.values.fold(0, (a, b) => a + b),
                    onAgregarAlCarrito: agregarAlCarrito,
                    onMostrarCarrito: () => mostrarCarrito(context)
                  ),
                ),
              ),
              SafeArea(
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: MediaQuery.of(context).size.width * 0.06,
                    vertical: MediaQuery.of(context).size.height * 0.01,
                  ),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () async {
                        await generarExcelInventario(_productos, gananciaTotal, widget.summary);
                        
                        // Cancelar temporalmente el timer de mensajes aleatorios
                        _motivationalTimer?.cancel();
                        
                        // Asegurar que el mensaje anterior se oculte antes de mostrar el nuevo
                        if (_showMotivationalMessage) {
                          _hideMotivationalMessage();
                        }
                        
                        // Mostrar mensaje motivador especial para venta exitosa
                        setState(() {
                          _currentMessage = MotivationalService.getSuccessMessage();
                          _showMotivationalMessage = true;
                        });
                        mostrarSnackBar(context, 'Reporte de feria generado', icon: Icons.file_download, color: Colors.green);
                        
                        // Reiniciar el timer de mensajes aleatorios después de un delay
                        Timer(const Duration(seconds: 6), () {
                          if (mounted) {
                            _startMotivationalMessages();
                          }
                        });
                      },
                    icon: Icon(
                      Icons.file_download, 
                      size: MediaQuery.of(context).size.width * 0.07,
                    ),
                    label: const Text('Finalizar feria y exportar reporte'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: theme.colorScheme.primary,
                      elevation: 12,
                      shadowColor: theme.colorScheme.primary.withOpacity(0.18),
                      padding: EdgeInsets.symmetric(
                        vertical: MediaQuery.of(context).size.height * 0.02,
                        horizontal: MediaQuery.of(context).size.width * 0.04,
                      ),
                      textStyle: TextStyle(
                        fontSize: MediaQuery.of(context).size.width * 0.04,
                        fontWeight: FontWeight.bold,
                      ),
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
                ),
              ),
            ],
          ),
          // Personaje motivador - debe estar al final para aparecer por encima
          if (_showMotivationalMessage && _currentMessage != null)
            CuteFrogMessageWidget(
              message: _currentMessage!['message']!,
              imagePath: _currentMessage!['image']!,
              character: _currentMessage!['character'],
              duration: const Duration(seconds: 4),
              onComplete: _hideMotivationalMessage,
            ),
        ],
      ),
    ),
    );
  }
}
