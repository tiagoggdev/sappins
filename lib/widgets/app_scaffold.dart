// lib/widgets/app_scaffold.dart
import 'package:flutter/material.dart';
import 'package:pines_inventory/constants/app_images.dart';

/// Scaffold personalizado que incluye un AppBar con logo Sapins y back button automático.
class AppScaffold extends StatelessWidget {
  final Widget body;
  final String title;
  final bool showAppBar;
  final List<Widget>? actions;
  final Widget? floatingActionButton;
  final FloatingActionButtonLocation? floatingActionButtonLocation;

  const AppScaffold({
    Key? key,
    required this.body,
    this.title = '',
    this.showAppBar = true,
    this.actions,
    this.floatingActionButton,
    this.floatingActionButtonLocation,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final canGoBack = Navigator.of(context).canPop();

    return Scaffold(
      backgroundColor: theme.colorScheme.background,
      appBar: showAppBar
          ? AppBar(
              backgroundColor: theme.colorScheme.primary,
              elevation: 0,
              automaticallyImplyLeading: false,
              title: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  if (canGoBack)
                    Padding(
                      padding: const EdgeInsets.only(right: 4.0),
                      child: BackButton(color: Colors.white),
                    ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 4.0),
                    child: Image.asset(AppImages.logo, height: 32),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      title,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              centerTitle: false,
              actions: actions,
            )
          : null,
      body: body,
      floatingActionButton: floatingActionButton,
      floatingActionButtonLocation: floatingActionButtonLocation,
    );
  }
}
