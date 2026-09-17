import 'package:flutter/material.dart';

import '../../../../core/responsive/breakpoints.dart';
import '../../../live/domain/live_info.dart';

/// Layout responsive del Live activo:
///
/// - Teléfono: video arriba + información abajo.
/// - Tablet: video a la izquierda + información a la derecha.
///
/// El controller de YouTube NO se crea aquí.
/// Este widget recibe el `player` construido por YoutubePlayerBuilder.
class LiveActiveSlot extends StatelessWidget {
  const LiveActiveSlot({
    super.key,
    required this.player,
    required this.info,
  });

  final Widget player;
  final LiveInfo info;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ResponsiveBuilder(
      builder: (context, screenSize) {
        final isTablet = screenSize == ScreenSize.tablet;

        return Container(
          margin: EdgeInsets.all(isTablet ? 12 : 12),
          // padding: EdgeInsets.all(isTablet ? 20 : 12),
          decoration: BoxDecoration(
            color: theme.colorScheme.primary,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: theme.colorScheme.primary.withOpacity(0.08),
                blurRadius: 10,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: isTablet
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ==================================================
                    // VIDEO
                    // ==================================================

                    Expanded(
                      flex: 3,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: player,
                      ),
                    ),

                    // ==================================================
                    // INFORMACIÓN
                    // ==================================================

                    Expanded(
                      flex: 2,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 8,
                          horizontal: 4,
                        ),
                        child: _LiveDetails(
                          info: info,
                        ),
                      ),
                    ),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // ================================================
                    // VIDEO
                    // ================================================

                    ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: player,
                    ),

                    // ================================================
                    // INFORMACIÓN
                    // ================================================

                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 16,
                      ),
                      child: _LiveDetails(
                        info: info,
                      ),
                    ),
                  ],
                ),
        );
      },
    );
  }
}

class _LiveDetails extends StatelessWidget {
  const _LiveDetails({
    required this.info,
  });

  final LiveInfo info;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // ============================================================
        // ESTADO EN DIRECTO
        // ============================================================

        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: theme.colorScheme.secondary,
                shape: BoxShape.circle,
              ),
            ),

            const SizedBox(width: 8),

            Text(
              'EN DIRECTO',
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.secondary,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.8,
              ),
            ),
          ],
        ),

        const SizedBox(height: 10),

        // ============================================================
        // TÍTULO
        // ============================================================

        Text(
          (info.title.isNotEmpty
                  ? info.title
                  : 'Transmisión en vivo')
              .toUpperCase(),
          style: theme.textTheme.titleLarge?.copyWith(
            color: theme.colorScheme.surface,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.3,
            height: 1.2,
          ),
        ),
      ],
    );
  }
}
