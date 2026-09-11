import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/social_actions.dart';
import '../../application/social_links_providers.dart';
import '../../domain/social_link.dart';

/// Fila de iconos llamativos para las redes prioritarias en el Home
/// (WhatsApp, YouTube, Facebook -- si estan activas). Filtra la misma
/// lista que usa la pantalla de Redes (`socialLinksProvider`), asi que
/// no hay una segunda fuente de datos que se pueda desincronizar.
///
/// Si ninguna de las 3 prioritarias esta activa todavia, no muestra
/// nada (ni placeholders ni "proximamente") -- `HomeScreen` decide si
/// vale la pena mostrar el titulo "Nuestras redes" segun esto.
class SocialPriorityRow extends ConsumerWidget {
  const SocialPriorityRow({super.key});

  static const _priorityNames = ['WhatsApp', 'YouTube', 'Facebook'];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final links = ref.watch(socialLinksProvider).valueOrNull ?? const <SocialLink>[];
    final priorityLinks =
        links.where((link) => _priorityNames.contains(link.name)).toList();

    if (priorityLinks.isEmpty) return const SizedBox.shrink();

    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Nuestras redes', style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            for (final link in priorityLinks)
              _PriorityButton(
                icon: link.icon,
                label: link.name,
                onTap: () => openSocialLink(context, link),
                color: theme.colorScheme.primaryContainer,
                iconColor: theme.colorScheme.onPrimaryContainer,
              ),
          ],
        ),
      ],
    );
  }
}

class _PriorityButton extends StatelessWidget {
  const _PriorityButton({
    required this.icon,
    required this.label,
    required this.onTap,
    required this.color,
    required this.iconColor,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color color;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        child: Column(
          children: [
            CircleAvatar(
              radius: 26,
              backgroundColor: color,
              child: Icon(icon, color: iconColor),
            ),
            const SizedBox(height: 6),
            Text(label, style: Theme.of(context).textTheme.labelMedium),
          ],
        ),
      ),
    );
  }
}
