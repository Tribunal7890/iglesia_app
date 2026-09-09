import 'package:flutter/material.dart';

import '../../application/social_actions.dart';
import '../../domain/social_links_data.dart';

/// Fila de iconos llamativos para las 3 redes prioritarias en el Home
/// (WhatsApp, YouTube, Facebook). Para el listado completo con las
/// demas redes, ver la pantalla de Redes (`SocialScreen`).
class SocialPriorityRow extends StatelessWidget {
  const SocialPriorityRow({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        for (final link in SocialLinksData.priority)
          _PriorityButton(
            icon: link.icon,
            label: link.name,
            onTap: () => openSocialLink(context, link),
            color: theme.colorScheme.primaryContainer,
            iconColor: theme.colorScheme.onPrimaryContainer,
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
