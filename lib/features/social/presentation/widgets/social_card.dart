import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:iglesia_app/core/constants/app_constants.dart';

import 'package:iglesia_app/core/theme/app_theme.dart';

import '../../application/social_actions.dart';
import '../../domain/social_link.dart';

/// Tarjeta grande para una red social, usada en la pantalla de Redes.
class SocialCard extends StatelessWidget {
  const SocialCard({
    super.key,
    required this.link,
  });

  final SocialLink link;

  Map<String, dynamic> _getNetworkData(BuildContext context) {
    final name = link.name.toLowerCase();

    if (name.contains('whatsapp')) {
      return {
        'color': AppColors.whatsappGreen,
        'subtitle': 'Contáctanos por WhatsApp',
        'button': 'Abrir chat de WhatsApp',
        'icon': AppConstants.whatsapp
      };
    }

    if (name.contains('youtube')) {
      return {
        'color': AppColors.youtubeRed,
        'subtitle': 'Mira nuestras transmisiones',
        'button': 'Abrir YouTube',
        'icon': AppConstants.youtube
      };
    }

    if (name.contains('facebook')) {
      return {
        'color': AppColors.facebookBlue,
        'subtitle': 'Síguenos en Facebook',
        'button': 'Abrir Facebook',
        'icon': AppConstants.facebook
      };
    }

    if (name.contains('tiktok')) {
      return {
        'color': AppColors.tiktokBlack,
        'subtitle': 'Síguenos en TikTok',
        'button': 'Abrir TikTok',
        'icon': AppConstants.tiktok
      };
    }

    if (name.contains('instagram')) {
      return {
        'color': AppColors.liveBadgeBg,
        'subtitle': 'Síguenos en Instagram',
        'button': 'Abrir Instagram',
        'icon': AppConstants.instagram
      };
    }

    if (name.contains('web') || name.contains('página')) {
      return {
        'color': Theme.of(context).colorScheme.secondary,
        'subtitle': 'Visita nuestra página web',
        'button': 'Visitar página web',
      };
    }

    return {
      'color': Theme.of(context).colorScheme.primary,
      'subtitle': 'Visita nuestras redes sociales',
      'button': 'Abrir',
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final networkData = _getNetworkData(context);

    final Color networkColor = networkData['color'];

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: theme.colorScheme.outlineVariant,
          width: 1,
        ),
      ),
      child: InkWell(
        onTap: () => openSocialLink(context, link),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Icono rectangular redondeado
              Container(
                padding: const EdgeInsets.all(12),
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: networkColor.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: SvgPicture.asset(
                  // AppConstants.whatsapp,
                  networkData['icon'],
                  fit: BoxFit.contain,
                  width: 26,
                ),
                // child: Icon(
                //   link.icon,
                //   color: networkColor,
                // ),
              ),

              const SizedBox(width: 16),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      link.name,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      networkData['subtitle'],
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () => openSocialLink(context, link),
                        icon: const Icon(
                          Icons.arrow_forward_rounded,
                          size: 18,
                        ),
                        label: Text(networkData['button']),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: networkColor,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(
                            vertical: 10,
                            horizontal: 16,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
