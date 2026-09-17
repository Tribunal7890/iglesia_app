import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iglesia_app/core/theme/app_theme.dart';

import '../../application/social_actions.dart';
import '../../application/social_links_providers.dart';
import '../../domain/social_link.dart';

/// Fila de iconos llamativos para las redes prioritarias en el Home
/// (WhatsApp, YouTube, Facebook -- si estan activas). Filtra la misma
/// lista que usa la pantalla de Redes (`socialLinksProvider`), asi que
/// no hay una segunda fuente de datos que se pueda desincronizar.
///
/// Si ninguna de las 3 prioritarias esta activa todavia, no muestra
/// nada (ni placeholders ni "proximamente"), titulo incluido.
class SocialPriorityRow extends ConsumerWidget {
  const SocialPriorityRow({super.key});

  static const _priorityNames = [
    'WhatsApp',
    'YouTube',
    'Facebook',
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final links =
        ref.watch(socialLinksProvider).valueOrNull ?? const <SocialLink>[];

    final priorityLinks =
        links.where((link) => _priorityNames.contains(link.name)).toList();

    // Mantiene el orden:
    // WhatsApp → YouTube → Facebook
    priorityLinks.sort(
      (a, b) => _priorityNames
          .indexOf(a.name)
          .compareTo(_priorityNames.indexOf(b.name)),
    );

    if (priorityLinks.isEmpty) {
      return const SizedBox.shrink();
    }

    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Nuestras redes',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Column(
          children: [
            for (int i = 0; i < priorityLinks.length; i++) ...[
              _PriorityCard(
                icon: priorityLinks[i].icon,
                label: priorityLinks[i].name,
                description: _descriptionFor(priorityLinks[i].name),
                onTap: () => openSocialLink(
                  context,
                  priorityLinks[i],
                ),
                backgroundColor: _backgroundColorFor(priorityLinks[i].name),
              ),
              if (i < priorityLinks.length - 1) const SizedBox(height: 10),
            ],
          ],
        ),
      ],
    );
  }

  static String _descriptionFor(String name) {
    switch (name) {
      case 'WhatsApp':
        return 'Escríbenos directamente';
      case 'YouTube':
        return 'Mira nuestras transmisiones';
      case 'Facebook':
        return 'Síguenos en Facebook';
      default:
        return 'Visita nuestras redes sociales';
    }
  }

  static Color _backgroundColorFor(String name) {
    switch (name) {
      case 'WhatsApp':
        return AppColors.greenWhatsApp;
      case 'YouTube':
        return AppColors.liveYoutube;
      case 'Facebook':
        return AppColors.liveFacebook;
      default:
        return AppColors.bgSurface;
    }
  }
}

class _PriorityCard extends StatelessWidget {
  const _PriorityCard({
    required this.icon,
    required this.label,
    required this.description,
    required this.onTap,
    required this.backgroundColor,
  });

  final IconData icon;
  final String label;
  final String description;
  final VoidCallback onTap;
  final Color backgroundColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Ink(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 14,
          ),
          decoration: BoxDecoration(
            color: AppColors.cardSurface,
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: backgroundColor.withOpacity(0.08),
                blurRadius: 20,
                spreadRadius: 1,
                offset: const Offset(0, 8),
              ),
            ],
            border: Border.all(color: AppColors.shadow),
          ),
          // decoration: BoxDecoration(
          //   color: theme.colorScheme.surface,
          //   borderRadius: BorderRadius.circular(18),
          //   border: Border.all(
          //     color: theme.dividerColor.withOpacity(0.5),
          //   ),
          //   boxShadow: [
          //     BoxShadow(
          //       color: Colors.black.withOpacity(0.08),
          //       blurRadius: 12,
          //       offset: const Offset(0, 5),
          //     ),
          //   ],
          // ),
          child: Row(
            children: [
              // LOGO
              CircleAvatar(
                radius: 27,
                backgroundColor: backgroundColor.withOpacity(0.15),
                child: Icon(
                  icon,
                  size: 28,
                  color: backgroundColor,
                ),
              ),

              const SizedBox(width: 14),

              // TEXTOS
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      description,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 8),

              // FLECHA
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 18,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
