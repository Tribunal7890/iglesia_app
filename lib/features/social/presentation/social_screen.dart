import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/responsive/breakpoints.dart';
import '../domain/social_link.dart';

/// Pantalla de redes sociales.
///
/// Solo muestra los enlaces oficiales y los abre externamente
/// (no se implementan los sistemas completos de cada red social).
class SocialScreen extends StatelessWidget {
  const SocialScreen({super.key});

  static final List<SocialLink> _links = [
    const SocialLink(
      name: 'YouTube',
      url: AppConstants.youtubeChannelUrl,
      icon: Icons.play_circle_outline,
    ),
    const SocialLink(
      name: 'Facebook',
      url: AppConstants.facebookUrl,
      icon: Icons.facebook,
    ),
    const SocialLink(
      name: 'Instagram',
      url: AppConstants.instagramUrl,
      icon: Icons.camera_alt_outlined,
    ),
    const SocialLink(
      name: 'TikTok',
      url: AppConstants.tiktokUrl,
      icon: Icons.music_note_outlined,
    ),
  ];

  Future<void> _open(BuildContext context, SocialLink link) async {
    final uri = Uri.tryParse(link.url);
    if (uri == null) return;

    final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No se pudo abrir ${link.name}')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Redes sociales')),
      body: SafeArea(
        child: ResponsiveBuilder(
          builder: (context, screenSize) {
            final horizontalPadding = responsiveValue<double>(
              context,
              phone: 16,
              tablet: 48,
            );

            if (screenSize == ScreenSize.tablet) {
              // En tablet aprovechamos el ancho con una grilla en vez de
              // una simple lista alargada.
              return GridView.builder(
                padding: EdgeInsets.symmetric(
                  horizontal: horizontalPadding,
                  vertical: 24,
                ),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisSpacing: 16,
                  crossAxisSpacing: 16,
                  childAspectRatio: 1.3,
                ),
                itemCount: _links.length,
                itemBuilder: (context, index) {
                  return _SocialCard(
                    link: _links[index],
                    onTap: () => _open(context, _links[index]),
                  );
                },
              );
            }

            return ListView.separated(
              padding: EdgeInsets.symmetric(
                horizontal: horizontalPadding,
                vertical: 24,
              ),
              itemCount: _links.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                return _SocialCard(
                  link: _links[index],
                  onTap: () => _open(context, _links[index]),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class _SocialCard extends StatelessWidget {
  const _SocialCard({required this.link, required this.onTap});

  final SocialLink link;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(link.icon, color: Theme.of(context).colorScheme.primary),
              const SizedBox(width: 12),
              Flexible(
                child: Text(
                  link.name,
                  style: Theme.of(context).textTheme.titleMedium,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
