import 'package:flutter/material.dart';

/// Contenido de la pestaña "Privacidad".
class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  static const _sections = <_PolicySection>[
    _PolicySection(
      title: 'Introducción',
      icon: Icons.info_outline,
      body:
          'Esta política de privacidad explica qué información recopila '
          'esta aplicación y cómo se utiliza.',
    ),
    _PolicySection(
      title: 'Información recopilada',
      icon: Icons.data_usage_outlined,
      body:
          'La aplicación no requiere registro ni cuenta de usuario. No se '
          'recopilan datos personales identificables más allá de lo '
          'necesario para el funcionamiento técnico, como el token de '
          'notificaciones push del dispositivo.',
    ),
    _PolicySection(
      title: 'Uso de la información',
      icon: Icons.manage_search_outlined,
      body:
          'La información técnica recopilada se utiliza únicamente para '
          'enviar notificaciones sobre transmisiones en vivo y para el '
          'funcionamiento básico de la aplicación.',
    ),
    _PolicySection(
      title: 'Servicios de terceros',
      icon: Icons.apps_outlined,
      body:
          'La aplicación utiliza servicios de terceros para proporcionar '
          'funciones como la reproducción de transmisiones y el envío '
          'de notificaciones.',
    ),
    _PolicySection(
      title: 'YouTube',
      icon: Icons.play_circle_outline,
      body:
          'Las transmisiones en vivo se reproducen mediante el reproductor '
          'oficial de YouTube. El uso de YouTube dentro de la aplicación '
          'está sujeto a las Condiciones del Servicio y la Política de '
          'Privacidad de Google/YouTube.',
    ),
    _PolicySection(
      title: 'Firebase',
      icon: Icons.cloud_outlined,
      body:
          'Se utiliza Firebase (Google) para almacenar el estado de la '
          'transmisión en vivo y para el envío de notificaciones push. '
          'Su uso está sujeto a la Política de Privacidad de Google.',
    ),
    _PolicySection(
      title: 'Notificaciones',
      icon: Icons.notifications_none_outlined,
      body:
          'Las notificaciones push son opcionales y pueden desactivarse '
          'en cualquier momento desde los ajustes del sistema operativo '
          'del dispositivo.',
    ),
    _PolicySection(
      title: 'Datos del usuario',
      icon: Icons.person_outline,
      body:
          'La aplicación no vende ni comparte datos con fines publicitarios. '
          'La única preferencia guardada localmente en el dispositivo es '
          'la elección del modo claro u oscuro.',
    ),
    _PolicySection(
      title: 'Seguridad',
      icon: Icons.lock_outline,
      body:
          'Se toman medidas razonables para proteger la información técnica '
          'manejada por la aplicación, dentro de las capacidades de los '
          'servicios de terceros utilizados.',
    ),
    _PolicySection(
      title: 'Contacto',
      icon: Icons.mail_outline,
      body:
          'Para consultas sobre esta política, puedes contactar a la iglesia '
          'a través de los canales oficiales listados en la pestaña Redes.',
    ),
    _PolicySection(
      title: 'Actualizaciones de la política',
      icon: Icons.update_outlined,
      body:
          'Esta política puede actualizarse periódicamente. Se recomienda '
          'revisarla ocasionalmente para conocer cualquier modificación.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
        children: [
          // ─────────────────────────────────────
          // ENCABEZADO
          // ─────────────────────────────────────
          _buildHeader(theme),

          const SizedBox(height: 20),

          // ─────────────────────────────────────
          // INTRODUCCIÓN
          // ─────────────────────────────────────
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: colorScheme.outlineVariant.withOpacity(0.55),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.verified_user_outlined,
                  size: 22,
                  color: colorScheme.secondary,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Tu privacidad es importante para nosotros. '
                    'A continuación encontrarás información sobre el '
                    'uso de datos y los servicios utilizados por esta app.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      height: 1.5,
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // ─────────────────────────────────────
          // SECCIONES
          // ─────────────────────────────────────
          for (int i = 0; i < _sections.length; i++) ...[
            _buildSection(
              context,
              _sections[i],
              index: i,
            ),

            if (i != _sections.length - 1)
              const SizedBox(height: 12),
          ],

          const SizedBox(height: 24),

          // ─────────────────────────────────────
          // PIE
          // ─────────────────────────────────────
          _buildFooter(theme),
        ],
      ),
    );
  }

  Widget _buildHeader(ThemeData theme) {
    final colorScheme = theme.colorScheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: colorScheme.secondary.withOpacity(0.14),
            shape: BoxShape.circle,
            border: Border.all(
              color: colorScheme.secondary.withOpacity(0.18),
            ),
          ),
          child: Icon(
            Icons.shield_outlined,
            color: colorScheme.secondary,
            size: 24,
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Privacidad',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Información sobre el uso de tus datos',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSection(
    BuildContext context,
    _PolicySection section, {
    required int index,
  }) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: colorScheme.outlineVariant.withOpacity(0.45),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: colorScheme.primary.withOpacity(0.10),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(
                  section.icon,
                  size: 20,
                  color: colorScheme.inversePrimary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  section.title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: colorScheme.onSurface,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          Text(
            section.body,
            style: theme.textTheme.bodyMedium?.copyWith(
              height: 1.55,
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFooter(ThemeData theme) {
    final colorScheme = theme.colorScheme;

    return Column(
      children: [
        Container(
          width: 40,
          height: 1,
          color: colorScheme.outlineVariant,
        ),
        const SizedBox(height: 14),
        Icon(
          Icons.shield_outlined,
          size: 18,
          color: colorScheme.outline,
        ),
        const SizedBox(height: 8),
        Text(
          'Política de privacidad',
          style: theme.textTheme.labelMedium?.copyWith(
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
            color: colorScheme.outline,
          ),
        ),
      ],
    );
  }
}

class _PolicySection {
  const _PolicySection({
    required this.title,
    required this.icon,
    required this.body,
  });

  final String title;
  final IconData icon;
  final String body;
}
