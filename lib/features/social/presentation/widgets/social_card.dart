import 'package:flutter/material.dart';

import '../../application/social_actions.dart';
import '../../domain/social_link.dart';

/// Tarjeta grande para una red social, usada en la pantalla de Redes.
/// Si la red no tiene URL configurada todavia, se muestra atenuada con
/// la etiqueta "Proximamente" en vez de desaparecer.
class SocialCard extends StatelessWidget {
  const SocialCard({super.key, required this.link});

  final SocialLink link;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isConfigured = link.isConfigured;

    return Card(
      child: InkWell(
        onTap: () => openSocialLink(context, link),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: isConfigured
                    ? theme.colorScheme.primaryContainer
                    : theme.colorScheme.surfaceContainerHighest,
                child: Icon(
                  link.icon,
                  color: isConfigured
                      ? theme.colorScheme.onPrimaryContainer
                      : theme.colorScheme.outline,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(link.name, style: theme.textTheme.titleMedium),
                    if (!isConfigured)
                      Text(
                        'Proximamente',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.outline,
                        ),
                      ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: theme.colorScheme.outline),
            ],
          ),
        ),
      ),
    );
  }
}
