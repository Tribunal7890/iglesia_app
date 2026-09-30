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
    final theme = Theme.of(context);
    return Container(
      height: 85,
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(
            color: theme.colorScheme.outlineVariant,
            width: 0,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: theme.colorScheme.onSurface.withOpacity(0.03),
            blurRadius: 2,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: NavigationBar(
        backgroundColor: theme.colorScheme.surface,
        selectedIndex: currentIndex,
        onDestinationSelected: onDestinationSelected,
        indicatorColor: Colors.transparent,
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home, color:theme.colorScheme.onSurface),
            label: 'Inicio',
          ),
          NavigationDestination(
            icon: const Icon(Icons.share_outlined),
            selectedIcon: Icon(Icons.share,color:theme.colorScheme.onSurface),
            label: 'Redes',
          ),
          NavigationDestination(
            icon: const Icon(Icons.lock_outline),
            selectedIcon: Icon(Icons.lock, color:theme.colorScheme.onSurface),
            label: 'Privacidad',
          ),
          NavigationDestination(
            icon: const Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings, color:theme.colorScheme.onSurface),
            label: 'Config.',
          ),
        ],
      ),
    );
  }
}
