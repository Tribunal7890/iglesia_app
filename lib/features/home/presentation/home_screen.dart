import 'package:flutter/material.dart';

import '../../social/presentation/widgets/social_priority_row.dart';
import 'widgets/welcome_section.dart';

/// Contenido del Home: Live -> bienvenida -> redes prioritarias.
///
/// `liveSlot` lo arma `MainScreen` (no este widget): ahi es donde vive
/// el `YoutubePlayerController` y el `YoutubePlayerBuilder`, porque para
/// que la pantalla completa oculte el AppBar y el NavigationBar,
/// `YoutubePlayerBuilder` tiene que envolver el Scaffold completo, no
/// solo esta pestaña. Ver el comentario en `main_screen.dart`.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.liveSlot});

  final Widget liveSlot;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.symmetric(vertical: 16),
        children: [
          liveSlot,

          const SizedBox(height: 20),

          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: WelcomeSection(),
          ),

          const SizedBox(height: 24),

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
