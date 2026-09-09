import 'package:flutter/material.dart';

import '../../live/presentation/widgets/live_section.dart';
import '../../social/presentation/widgets/social_priority_row.dart';
import 'widgets/welcome_section.dart';

/// Contenido del Home.
///
/// Ya no es una pantalla con su propio Scaffold/AppBar: `MainScreen` es
/// quien pone el `ChurchAppBar` y el menu inferior. Esto es solo el
/// contenido de la pestaña "Home" dentro de ese contenedor.
///
/// Orden de secciones (tal como se pidio): Live -> texto de bienvenida
/// -> redes sociales prioritarias.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.symmetric(vertical: 16),
        children: [
          // Seccion 1: Live. Ocupa una posicion destacada (primera cosa
          // que se ve al entrar). Misma logica/estado que ya funcionaba,
          // solo reempaquetada como seccion (ver live_section.dart).
          const LiveSection(),

          const SizedBox(height: 20),

          // Seccion 2: texto de bienvenida.
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: WelcomeSection(),
          ),

          const SizedBox(height: 24),

          // Seccion 3: redes sociales (version prioritaria; el listado
          // completo esta en la pestaña Redes).
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Nuestras redes',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                const SocialPriorityRow(),
              ],
            ),
          ),

          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
