import 'package:flutter/material.dart';

/// Menu inferior unico de la app. Vive solo en `MainScreen`; ninguna
/// pantalla individual crea su propio bottom nav.
///
/// Se usa `NavigationBar` (Material 3) en vez de `BottomNavigationBar`
/// porque el tema del proyecto ya usa Material 3 (`useMaterial3: true`
/// en `AppTheme`), y `NavigationBar` es el widget de Flutter pensado
/// para ese lenguaje visual.
class AppBottomNavigation extends StatelessWidget {
  const AppBottomNavigation({
    super.key,
    required this.currentIndex,
    required this.onDestinationSelected,
  });

  final int currentIndex;
  final ValueChanged<int> onDestinationSelected;

  @override
  Widget build(BuildContext context) {
    return NavigationBar(
      selectedIndex: currentIndex,
      onDestinationSelected: onDestinationSelected,
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.home_outlined),
          selectedIcon: Icon(Icons.home),
          label: 'Home',
        ),
        NavigationDestination(
          icon: Icon(Icons.share_outlined),
          selectedIcon: Icon(Icons.share),
          label: 'Redes',
        ),
        NavigationDestination(
          icon: Icon(Icons.lock_outline),
          selectedIcon: Icon(Icons.lock),
          label: 'Privacidad',
        ),
        NavigationDestination(
          icon: Icon(Icons.settings_outlined),
          selectedIcon: Icon(Icons.settings),
          label: 'Config.',
        ),
      ],
    );
  }
}
