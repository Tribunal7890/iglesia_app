import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/responsive/breakpoints.dart';
import '../../../core/router/app_routes.dart';

/// Pantalla de inicio.
///
/// Por ahora muestra informacion basica de la iglesia y accesos a
/// Live / Redes sociales. El estado real del Live (isLive, titulo, etc.)
/// se conectara a Firestore en la siguiente etapa; aqui solo se deja
/// preparada la estructura visual y responsive.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppConstants.churchName)),
      body: SafeArea(
        child: ResponsiveBuilder(
          builder: (context, screenSize) {
            final horizontalPadding = responsiveValue<double>(
              context,
              phone: 16,
              tablet: 48,
            );

            final content = _HomeContent(
              onLiveTap: () => context.push(AppRoutes.live),
              onSocialTap: () => context.push(AppRoutes.social),
            );

            return SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: horizontalPadding,
                vertical: 24,
              ),
              child: ConstrainedBox(
                // En tablets no dejamos que el contenido se estire sin
                // limite: se centra con un ancho maximo legible.
                constraints: BoxConstraints(
                  maxWidth: screenSize == ScreenSize.tablet ? 720 : double.infinity,
                ),
                child: content,
              ),
            );
          },
        ),
      ),
    );
  }
}

class _HomeContent extends StatelessWidget {
  const _HomeContent({required this.onLiveTap, required this.onSocialTap});

  final VoidCallback onLiveTap;
  final VoidCallback onSocialTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          AppConstants.churchName,
          style: theme.textTheme.headlineSmall,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          AppConstants.churchDescription,
          style: theme.textTheme.bodyMedium,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 32),
        // Placeholder del estado del live. Se reemplaza por datos reales
        // de Firestore en la siguiente etapa.
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Icon(
                  Icons.circle,
                  size: 12,
                  color: theme.colorScheme.outline,
                ),
                const SizedBox(height: 12),
                Text(
                  'Sin transmision activa por el momento',
                  style: theme.textTheme.bodyLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: onLiveTap,
                  icon: const Icon(Icons.play_arrow),
                  label: const Text('Ver transmision'),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        OutlinedButton.icon(
          onPressed: onSocialTap,
          icon: const Icon(Icons.share),
          label: const Text('Redes sociales'),
        ),
      ],
    );
  }
}
