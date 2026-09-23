import 'package:flutter/material.dart';

/// Contenido de la pestaña "Privacidad". Texto de placeholder,
/// organizado en las secciones pedidas, listo para reemplazar despues
/// por la politica oficial de la iglesia (ver `_sections` abajo).
class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  static const _sections = <_PolicySection>[
    _PolicySection(
      title: 'Introducción',
      body: 'Esta politica de privacidad explica que informacion recopila '
          'esta aplicacion y como se utiliza. Reemplazar este texto por '
          'la politica oficial de la iglesia.',
    ),
    _PolicySection(
      title: 'Información recopilada',
      body: 'La aplicacion no requiere registro ni cuenta de usuario. No se '
          'recopilan datos personales identificables mas alla de lo '
          'necesario para el funcionamiento tecnico (por ejemplo, el '
          'token de notificaciones push del dispositivo).',
    ),
    _PolicySection(
      title: 'Uso de la información',
      body: 'La informacion tecnica recopilada se usa unicamente para '
          'enviar notificaciones sobre transmisiones en vivo y para el '
          'funcionamiento basico de la aplicacion.',
    ),
    _PolicySection(
      title: 'Servicios de terceros',
      body: 'La aplicacion utiliza los siguientes servicios de terceros '
          'para funcionar:',
    ),
    _PolicySection(
      title: 'YouTube',
      body: 'Las transmisiones en vivo se reproducen mediante el '
          'reproductor oficial de YouTube. El uso de YouTube dentro de '
          'la app esta sujeto a las Condiciones del Servicio y la '
          'Politica de Privacidad de Google/YouTube.',
    ),
    _PolicySection(
      title: 'Firebase',
      body: 'Se utiliza Firebase (Google) para almacenar el estado de la '
          'transmision en vivo y para el envio de notificaciones push. '
          'Sujeto a la Politica de Privacidad de Google.',
    ),
    _PolicySection(
      title: 'Notificaciones',
      body: 'Las notificaciones push son opcionales: se pueden desactivar '
          'en cualquier momento desde los ajustes del sistema operativo '
          'del dispositivo.',
    ),
    _PolicySection(
      title: 'Datos del usuario',
      body: 'La aplicacion no vende ni comparte datos con fines '
          'publicitarios. La unica preferencia guardada localmente en el '
          'dispositivo es la eleccion de modo claro/oscuro.',
    ),
    _PolicySection(
      title: 'Seguridad',
      body: 'Se toman medidas razonables para proteger la informacion '
          'tecnica manejada por la aplicacion, dentro de las '
          'capacidades de los servicios de terceros utilizados.',
    ),
    _PolicySection(
      title: 'Contacto',
      body: 'Para consultas sobre esta politica, contactar a la iglesia a '
          'traves de los canales oficiales listados en la pestaña Redes.',
    ),
    _PolicySection(
      title: 'Actualizaciones de la política',
      body: 'Esta politica puede actualizarse periodicamente. Se '
          'recomienda revisarla ocasionalmente.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(vertical:12,horizontal:16),
                decoration: BoxDecoration(
                  color: theme.colorScheme.secondary.withOpacity(0.22),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.shield_outlined,
                  color: theme.colorScheme.secondary,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'Política de privacidad',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          for (final section in _sections) ...[
            Text(section.title, style: theme.textTheme.titleMedium),
            const SizedBox(height: 6),
            Text(section.body, style: theme.textTheme.bodyMedium),
            const SizedBox(height: 20),
          ],
        ],
      ),
    );
  }
}

class _PolicySection {
  const _PolicySection({required this.title, required this.body});

  final String title;
  final String body;
}
