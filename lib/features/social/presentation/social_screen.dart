import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iglesia_app/core/theme/app_theme.dart';

import '../application/social_links_providers.dart';
import 'widgets/social_card.dart';

/// Contenido de la pestaña "Redes": listado completo con tarjetas
/// grandes para las redes activas en Firestore (`social/{red}` con
/// `enabled == true` y URL configurada). Maneja los 4 estados: cargando,
/// con datos, vacio (ninguna red activa todavia) y error.
class SocialScreen extends ConsumerWidget {
  const SocialScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final linksAsync = ref.watch(socialLinksProvider);

    return SafeArea(
      child: Column(
        children: [
          _buildHeroIntroduction(theme),
          Expanded(
            child: linksAsync.when(
              loading: () => const Center(
                child: CircularProgressIndicator(),
              ),
              error: (error, _) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    'No se pudo cargar la información de redes sociales.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
              ),
              data: (links) {
                if (links.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        'Todavía no hay redes sociales configuradas.',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ),
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: links.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    return SocialCard(link: links[index]);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

Widget _buildHeroIntroduction(dynamic theme) {
    return Column(
      children: [
        const SizedBox(height: 15),
        const Icon(
          Icons.favorite_border_rounded,
          size: 42,
          color: Color.fromARGB(255, 130, 207, 255),
        ),
        const SizedBox(height: 12),
        Text(
          'Conéctate con nosotros',
          textAlign: TextAlign.center,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: theme.colorScheme.onSurface,
            letterSpacing: -0.3,
          ),
        ),
        const SizedBox(height: 8),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.0),
          child: Text(
            'Sé parte de nuestra comunidad en línea y mantente al tanto de todas nuestras actividades.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: AppColors.textSecondary,
              height: 1.45,
            ),
          ),
        ),
      ],
    );
  }
