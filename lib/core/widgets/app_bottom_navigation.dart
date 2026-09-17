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
    return Container(
      decoration: const BoxDecoration(
        // color: Theme.of(context).colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 1,
            spreadRadius: 0,
            offset: Offset(0, -1), // 👈 sombra hacia arriba
          ),
        ],
      ),
      child: NavigationBar(
        selectedIndex: currentIndex,
        onDestinationSelected: onDestinationSelected,
        indicatorColor: Colors.transparent,
        elevation: 6,
        backgroundColor: Theme.of(context).colorScheme.surface,

        labelTextStyle: WidgetStateProperty.resolveWith<TextStyle>( (states) { if (states.contains(WidgetState.selected)) { return const TextStyle( fontWeight: FontWeight.w700, ); } return const TextStyle( fontWeight: FontWeight.w500, ); }, ),
        
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon:
                Icon(Icons.home, color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.bold),
            label: 'Inicio',
          ),
          NavigationDestination(
            icon: const Icon(Icons.share_outlined),
            selectedIcon:
                Icon(Icons.share, color: Theme.of(context).colorScheme.primary),
            label: 'Redes',
          ),
          NavigationDestination(
            icon: const Icon(Icons.lock_outline),
            selectedIcon:
                Icon(Icons.lock, color: Theme.of(context).colorScheme.primary),
            label: 'Privacidad',
          ),
          NavigationDestination(
            icon: const Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings,
                color: Theme.of(context).colorScheme.primary),
            label: 'Config.',
          ),
        ],
      ),
    );
  }
}
