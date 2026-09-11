import 'package:flutter/material.dart';

import '../../application/social_actions.dart';
import '../../domain/social_link.dart';

/// Tarjeta grande para una red social, usada en la pantalla de Redes.
///
/// Ya no maneja un estado "Proximamente" atenuado: la lista que recibe
/// (`socialLinksProvider`) ya viene filtrada a redes activas y con URL
/// (`enabled == true` en Firestore) -- las que no cumplan simplemente
/// no llegan a existir en la lista, no se muestran deshabilitadas.
class SocialCard extends StatelessWidget {
  const SocialCard({super.key, required this.link});

  final SocialLink link;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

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
                backgroundColor: theme.colorScheme.primaryContainer,
                child: Icon(link.icon, color: theme.colorScheme.onPrimaryContainer),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(link.name, style: theme.textTheme.titleMedium),
              ),
              Icon(Icons.chevron_right, color: theme.colorScheme.outline),
            ],
          ),
        ),
      ),
    );
  }
}
