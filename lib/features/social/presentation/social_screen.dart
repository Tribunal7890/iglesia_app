import 'package:flutter/material.dart';

import '../domain/social_links_data.dart';
import 'widgets/social_card.dart';

/// Contenido de la pestaña "Redes": listado completo con tarjetas
/// grandes para todas las redes (a diferencia de la fila compacta y
/// prioritaria del Home). Igual que Home, ya no tiene Scaffold/AppBar
/// propio: eso lo da `MainScreen`.
class SocialScreen extends StatelessWidget {
  const SocialScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: SocialLinksData.all.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          return SocialCard(link: SocialLinksData.all[index]);
        },
      ),
    );
  }
}
