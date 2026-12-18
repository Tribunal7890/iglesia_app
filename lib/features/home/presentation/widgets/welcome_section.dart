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
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 20),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        message,
        textAlign: TextAlign.center,
        style: theme.textTheme.headlineSmall?.copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
