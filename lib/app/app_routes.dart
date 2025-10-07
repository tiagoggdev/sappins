// lib/app/app_routes.dart
import 'package:flutter/material.dart';
import 'package:pines_inventory/models/inventory_summary.dart';
import 'package:pines_inventory/models/pin.dart';
import 'package:pines_inventory/pages/fair_screen.dart';
import 'package:pines_inventory/pages/home/home_screen.dart';
import 'package:pines_inventory/pages/init_fair_screen.dart';

class AppRoutes {
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case '/':
        return MaterialPageRoute(builder: (_) => ImportInventoryPage());
     case '/fair':
      final args = settings.arguments as Map<String, dynamic>;
      final productos = args['productos'] as List<Pin>;
      final summary = args['summary'] as InventorySummary;

      return MaterialPageRoute(
        builder: (_) => FairScreen(productos: productos, summary: summary),
      );
      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(child: Text('Ruta no encontrada')),
          ),
        );
    }
  }
}
