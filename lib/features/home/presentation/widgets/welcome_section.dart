import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iglesia_app/core/theme/app_theme.dart';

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
      // width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 20),
      decoration: BoxDecoration(
        color: AppColors.cardSurface,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: theme.colorScheme.primary.withOpacity(0.08),
            blurRadius: 10,
            spreadRadius: 1,
            offset: const Offset(0, 8),
          ),
        ],
        border: Border.all(color: AppColors.shadow),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: const BoxDecoration(
              color: Color(0xFFFEF3C7),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.auto_awesome,
                color: AppColors.fireGold, size: 24),
          ),
          const SizedBox(height: 10),
          const Text(
            'PAZ A VOSOTROS',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.6,
              color: AppColors.fireGold,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            message,
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w600,
              fontSize: 18.5,
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Un altar vivo de fe, sanidad divina y restauración para las familias de todas las naciones.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              color: AppColors.textMuted,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }
}
