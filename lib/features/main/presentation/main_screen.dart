import 'package:flutter/material.dart';

import '../../../core/widgets/app_bottom_navigation.dart';
import '../../../core/widgets/church_app_bar.dart';
import '../../home/presentation/home_screen.dart';
import '../../privacy/presentation/privacy_policy_screen.dart';
import '../../settings/presentation/settings_screen.dart';
import '../../social/presentation/social_screen.dart';

/// Contenedor principal de la app: un unico `Scaffold` con `ChurchAppBar`
/// y `AppBottomNavigation` compartidos por las 4 pestañas (Home, Redes,
/// Privacidad, Configuracion).
///
/// Se usa `IndexedStack` (no `Navigator`/rutas por pestaña) para que el
/// estado de cada pantalla se preserve al cambiar de pestaña (por
/// ejemplo, el scroll o el reproductor del Live no se reinician al ir a
/// otra pestaña y volver).
///
/// El indice seleccionado es un simple `State` local, no un provider de
/// Riverpod: es puramente estado de UI de esta pantalla, y el proyecto
/// ya sigue el criterio de no usar Riverpod donde no hace falta.
class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _index = 0;

  static const _tabs = [
    HomeScreen(),
    SocialScreen(),
    PrivacyPolicyScreen(),
    SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const ChurchAppBar(),
      body: IndexedStack(index: _index, children: _tabs),
      bottomNavigationBar: AppBottomNavigation(
        currentIndex: _index,
        onDestinationSelected: (index) => setState(() => _index = index),
      ),
    );
  }
}
