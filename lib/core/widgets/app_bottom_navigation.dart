import 'package:flutter/material.dart';
import 'package:iglesia_app/core/theme/app_theme.dart';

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
      backgroundColor: Colors.white,
      indicatorColor: AppColors.primaryBlue.withOpacity(0.12),
      elevation: 6,
      selectedIndex: currentIndex,
      onDestinationSelected: onDestinationSelected,
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.home_outlined),
          selectedIcon: Icon(Icons.home, color: AppColors.primaryBlue),
          label: 'Inicio',
        ),
        NavigationDestination(
          icon: Icon(Icons.share_outlined),
          selectedIcon: Icon(Icons.share, color: AppColors.primaryBlue),
          label: 'Redes',
        ),
        NavigationDestination(
          icon: Icon(Icons.lock_outline),
          selectedIcon: Icon(Icons.lock, color: AppColors.primaryBlue),
          label: 'Políticas',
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
