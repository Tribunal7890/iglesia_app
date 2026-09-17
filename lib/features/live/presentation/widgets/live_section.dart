import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';

import '../../../../core/responsive/breakpoints.dart';
import '../../application/live_providers.dart';
import '../../domain/live_info.dart';
import '../../domain/live_state.dart';

/// Seccion del Live para insertar dentro del Home.
///
/// Esta es la misma logica que antes vivia en `live_screen.dart` como
/// pantalla propia (mismo `liveStateProvider`, mismos 4 estados, mismo
/// `YoutubePlayerController` con los mismos flags, mismo mecanismo de
/// pantalla completa vía `YoutubePlayerBuilder`) — solo se reempaqueto
/// para poder embeberse en el Home en vez de ser una ruta separada. No
/// se toco nada de Firestore, del provider ni del reproductor en si.
class LiveSection extends ConsumerWidget {
  const LiveSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(liveStateProvider);

    return switch (state) {
      LiveLoading() => const _CenteredMessage(
          child: CircularProgressIndicator(),
        ),
      LiveError(:final message) => _CenteredMessage(
          child: _StatusMessage(
            icon: Icons.error_outline,
            text: 'Ocurrio un problema al cargar la transmision.\n$message',
          ),
        ),
      LiveInactive() => const _CenteredMessage(
          child: _StatusMessage(
            icon: Icons.live_tv_outlined,
            text: 'Actualmente no hay una transmision en vivo.',
          ),
        ),
      LiveActive(:final info) =>
        _LiveActivePlayer(key: ValueKey(info.videoId), info: info),
    };
  }
}

class _LiveActivePlayer extends StatefulWidget {
  const _LiveActivePlayer({super.key, required this.info});

  final LiveInfo info;

  @override
  State<_LiveActivePlayer> createState() => _LiveActivePlayerState();
}

class _LiveActivePlayerState extends State<_LiveActivePlayer> {
  late final YoutubePlayerController _controller;

  @override
  void initState() {
    super.initState();
    _controller = YoutubePlayerController(
      initialVideoId: widget.info.videoId,
      flags: const YoutubePlayerFlags(
        autoPlay: true,
        mute: false,
        isLive: true,
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final details = _LiveDetails(info: widget.info);

    return YoutubePlayerBuilder(
      player: YoutubePlayer(
        controller: _controller,
        aspectRatio: 16 / 9,
        showVideoProgressIndicator: false,
        progressIndicatorColor: Theme.of(context).colorScheme.primary,
      ),
      builder: (context, player) {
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
                color: theme.colorScheme.secondary,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              'EN DIRECTO 2',
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.secondary,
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

class _CenteredMessage extends StatelessWidget {
  const _CenteredMessage({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Center(child: child),
    );
  }
}

class _StatusMessage extends StatelessWidget {
  const _StatusMessage({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final iconSize = responsiveValue<double>(context, phone: 40, tablet: 56);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: iconSize, color: Theme.of(context).colorScheme.outline),
        const SizedBox(height: 12),
        Text(
          text,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      ],
    );
  }
}
