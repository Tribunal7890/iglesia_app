import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:iglesia_app/core/constants/app_constants.dart';
import 'package:iglesia_app/core/theme/app_theme.dart';

import '../../application/social_actions.dart';
import '../../application/social_links_providers.dart';
import '../../domain/social_link.dart';

/// Redes prioritarias mostradas en el Home.
///
/// WhatsApp tiene mayor protagonismo visual y ocupa todo el ancho.
/// YouTube y Facebook aparecen debajo en una misma fila.
///
/// Los logotipos se cargan desde archivos SVG para conservar su calidad
/// en cualquier tamaño de pantalla.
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
    final colorScheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (whatsapp != null)
          _WhatsAppCard(
            link: whatsapp,
            onTap: () => openSocialLink(context, whatsapp),
          ),
        if (whatsapp != null && (youtube != null || facebook != null))
          const SizedBox(height: 20),
        if (youtube != null || facebook != null) ...[
          Text(
            'Nuestras redes',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              if (youtube != null)
                Expanded(
                  child: _SocialCard(
                    link: youtube,
                    logoAsset: AppConstants.youtube,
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
                    logoAsset: AppConstants.facebook,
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
    final colorScheme = theme.colorScheme;

    return Material(
      color: colorScheme.primary,
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
          ),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: SvgPicture.asset(
                  AppConstants.whatsapp,
                  fit: BoxFit.contain,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '¿Necesitas comunicarte?',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: colorScheme.onPrimary,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Escríbenos directamente por WhatsApp',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onPrimary.withValues(alpha: 0.90),
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 16,
                color: colorScheme.onPrimary,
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
    required this.logoAsset,
    required this.subtitle,
    required this.onTap,
    required this.iconBackground,
    required this.iconColor,
  });

  final SocialLink link;
  final String logoAsset;
  final String subtitle;
  final VoidCallback onTap;
  final Color iconBackground;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Material(
      color: colorScheme.surfaceContainer,
      borderRadius: BorderRadius.circular(15),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(
            vertical: 16,
            horizontal: 12,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15),
            border: Border.all(
              color: colorScheme.outlineVariant,
            ),
          ),
          child: Column(
            children: [
              Container(
                width: 52,
                height: 52,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: iconBackground.withValues(alpha: 0.15),
                  shape: BoxShape.rectangle,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: SvgPicture.asset(
                  logoAsset,
                  fit: BoxFit.contain,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                link.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
