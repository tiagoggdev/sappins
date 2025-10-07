import 'package:flutter/material.dart';
import 'package:pines_inventory/app/app_routes.dart';
import 'package:pines_inventory/pages/home/home_screen.dart';
import 'package:pines_inventory/constants/app_theme.dart';

class AppWidget extends StatelessWidget {
  const AppWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Inventario de Pines',
      home: ImportInventoryPage(),
      debugShowCheckedModeBanner: false,
      onGenerateRoute: AppRoutes.generateRoute,
      theme: AppTheme.defaultTheme,
    );
  }
}
