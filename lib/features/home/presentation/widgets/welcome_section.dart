import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../church/application/church_settings_providers.dart';

/// Texto de bienvenida del Home.
///
/// Muestra `settings/church.description` (lo que el administrador
/// configura como "Descripción" en el panel -- Etapa 4). Mientras
/// carga o si el documento no existe todavia, usa
/// `AppConstants.welcomeMessage` como reserva, para no dejar la
/// sección vacía.
class WelcomeSection extends ConsumerWidget {
  const WelcomeSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final settings = ref.watch(churchSettingsProvider).valueOrNull;

    final message = settings?.description.isNotEmpty == true
        ? settings!.description
        : AppConstants.welcomeMessage;

    return Container(
      // padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(18),
        // border: Border.all(color: theme.colorScheme.onPrimaryContainer),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(vertical:12,horizontal:16),
            decoration: BoxDecoration(
              color: theme.colorScheme.secondary.withOpacity(0.22),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.auto_awesome, color: theme.colorScheme.secondary, size: 25),
          ),
          // const SizedBox(height: 10),
          // Text(
          //   'PAZ A VOSOTROS',
          //   style: theme.textTheme.titleSmall?.copyWith(
          //     fontWeight: FontWeight.bold,
          //     letterSpacing: 1.6,
          //     color: theme.colorScheme.secondary,
          //   )
          //   ),
          const SizedBox(height: 14),
          Text(
            AppConstants.welcomeMessage,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            AppConstants.welcomeMessageSlogan,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              height: 1.45,
            ),
          ),
        ],
      ),
    );

    // return Container(
    //   width: double.infinity,
    //   padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 20),
    //   decoration: BoxDecoration(
    //     color: theme.colorScheme.surfaceContainer,
    //     borderRadius: BorderRadius.circular(20),
    //   ),
    //   child: Text(
    //     message,
    //     textAlign: TextAlign.center,
    //     style: theme.textTheme.headlineSmall?.copyWith(
    //       fontWeight: FontWeight.w600,
    //     ),
    //   ),
    // );
  }
}
