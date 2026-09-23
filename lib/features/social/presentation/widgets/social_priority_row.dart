import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iglesia_app/core/theme/app_theme.dart';

import '../../application/social_actions.dart';
import '../../application/social_links_providers.dart';
import '../../domain/social_link.dart';

/// Redes prioritarias mostradas en el Home.
/// WhatsApp tiene mayor protagonismo visual y ocupa todo el ancho.
/// YouTube y Facebook aparecen debajo en una misma fila.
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

    if (priorityLinks.isEmpty) {
      return const SizedBox.shrink();
    }

    final whatsapp =
        priorityLinks.where((link) => link.name == 'WhatsApp').firstOrNull;

    final youtube =
        priorityLinks.where((link) => link.name == 'YouTube').firstOrNull;

    final facebook =
        priorityLinks.where((link) => link.name == 'Facebook').firstOrNull;

    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 12),
        if (whatsapp != null)
          _WhatsAppCard(
            link: whatsapp,
            onTap: () => openSocialLink(context, whatsapp),
          ),
        const SizedBox(height: 12),
        Text(
          'Nuestras redes',
          style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: theme.colorScheme.onSurfaceVariant),
        ),
        if (youtube != null || facebook != null) ...[
          const SizedBox(height: 12),
          Row(
            children: [
              if (youtube != null)
                Expanded(
                  child: _SocialCard(
                    link: youtube,
                    subtitle: 'Síguenos',
                    onTap: () => openSocialLink(context, youtube),
                    iconBackground: AppColors.youtubeRed.withOpacity(0.11),
                    iconColor: AppColors.youtubeRed,
                  ),
                ),
              if (youtube != null && facebook != null)
                const SizedBox(width: 12),
              if (facebook != null)
                Expanded(
                  child: _SocialCard(
                    link: facebook,
                    subtitle: 'Síguenos',
                    onTap: () => openSocialLink(context, facebook),
                    iconBackground: AppColors.facebookBlue.withOpacity(0.11),
                    iconColor: AppColors.facebookBlue,
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

class _WhatsAppCard extends StatelessWidget {
  const _WhatsAppCard({
    required this.link,
    required this.onTap,
  });

  final SocialLink link;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Material(
      color: AppColors.whatsappGreen,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: AppColors.whatsappGreen.withOpacity(0.30),
            ),
            // boxShadow: [
            //   BoxShadow(
            //     color: theme.colorScheme.surfaceContainer.withOpacity(0.22),
            //     blurRadius: 8,
            //     offset: const Offset(0, 6),
            //   ),
            // ],
          ),
          child: Row(
            children: [
              // Icono
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.31),
                  shape: BoxShape.rectangle,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  link.icon,
                  color: Colors.white,
                  size: 27,
                ),
              ),

              const SizedBox(width: 14),

              // Texto
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '¿Necesitas comunicarte?',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: theme.colorScheme.onPrimary
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Escríbenos directamente por Whatsapp...',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onPrimary,
                      ),
                    ),
                  ],
                ),
              ),

              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 16,
                color: theme.colorScheme.onPrimary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SocialCard extends StatelessWidget {
  const _SocialCard({
    required this.link,
    required this.subtitle,
    required this.onTap,
    required this.iconBackground,
    required this.iconColor,
  });

  final SocialLink link;
  final String subtitle;
  final VoidCallback onTap;
  final Color iconBackground;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Material(
      color: theme.colorScheme.surfaceContainer,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(
            vertical: 14,
            horizontal: 12,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
                color: theme.colorScheme.onSurfaceVariant.withOpacity(0.25)),
          ),
          child: Column(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: iconBackground.withValues(alpha: 0.15),
                  shape: BoxShape.rectangle,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  link.icon,
                  color: iconColor,
                  size: 22,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                link.name,
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
