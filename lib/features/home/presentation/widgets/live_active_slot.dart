import 'package:flutter/material.dart';

import '../../../../core/responsive/breakpoints.dart';
import '../../../live/domain/live_info.dart';

/// Layout responsive del Live activo: video + detalles, lado a lado en
/// tablet, apilados en telefono. Recibe `player` ya construido (el
/// widget que entrega `YoutubePlayerBuilder`) -- este widget no crea ni
/// conoce el `YoutubePlayerController`; eso lo maneja `MainScreen`, que
/// es quien necesita envolver toda la app en `YoutubePlayerBuilder` para
/// que la pantalla completa funcione (ver comentario en
/// main_screen.dart).
class LiveActiveSlot extends StatelessWidget {
  const LiveActiveSlot({super.key, required this.player, required this.info});

  final Widget player;
  final LiveInfo info;

  @override
  Widget build(BuildContext context) {
    final details = _LiveDetails(info: info);

    return ResponsiveBuilder(
      builder: (context, screenSize) {
        if (screenSize == ScreenSize.tablet) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 3, child: player),
              Expanded(
                flex: 2,
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: details,
                ),
              ),
            ],
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            player,
            Padding(
              padding: const EdgeInsets.all(16),
              child: details,
            ),
          ],
        );
      },
    );
  }
}

class _LiveDetails extends StatelessWidget {
  const _LiveDetails({required this.info});

  final LiveInfo info;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: theme.colorScheme.error,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              'EN VIVO',
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.error,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          info.title.isNotEmpty ? info.title : 'Transmision en vivo',
          style: theme.textTheme.titleLarge,
        ),
      ],
    );
  }
}
