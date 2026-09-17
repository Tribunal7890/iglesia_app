import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';

import '../../../core/responsive/breakpoints.dart';
import '../application/live_providers.dart';
import '../domain/live_info.dart';
import '../domain/live_state.dart';

/// Pantalla del Live.
///
/// Consume [liveStateProvider]. Cuando hay un Live activo, delega en
/// [_LiveActiveScreen], que maneja su propio Scaffold envuelto en
/// [YoutubePlayerBuilder] (necesario para que la pantalla completa y el
/// cambio de orientacion funcionen). Para el resto de los estados, usa un
/// Scaffold simple comun.
class LiveScreen extends ConsumerWidget {
  const LiveScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(liveStateProvider);

    if (state is LiveActive) {
      // key: si cambia el video (nuevo Live), se reconstruye todo el
      // controller en vez de reutilizar uno apuntando al video anterior.
      return _LiveActiveScreen(key: ValueKey(state.info.videoId), info: state.info);
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Transmision en vivo')),
      body: SafeArea(
        child: switch (state) {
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
          // No deberia llegar aca (ya se maneja arriba), pero el switch
          // exhaustivo sobre el sealed class LiveState lo exige.
          LiveActive() => const SizedBox.shrink(),
        },
      ),
    );
  }
}

/// Pantalla completa (Scaffold propio) para cuando hay un Live activo.
///
/// [YoutubePlayerBuilder] envuelve todo el Scaffold: cuando el usuario
/// toca el boton de pantalla completa del reproductor, el paquete
/// reemplaza temporalmente este arbol por una ruta a pantalla completa
/// (ocultando el AppBar), bloquea la orientacion a horizontal, y al
/// salir restaura todo automaticamente. No hace falta manejar eso a mano.
class _LiveActiveScreen extends StatefulWidget {
  const _LiveActiveScreen({super.key, required this.info});

  final LiveInfo info;

  @override
  State<_LiveActiveScreen> createState() => _LiveActiveScreenState();
}

class _LiveActiveScreenState extends State<_LiveActiveScreen> {
  late final YoutubePlayerController _controller;

  @override
  void initState() {
    super.initState();
    _controller = YoutubePlayerController(
      initialVideoId: widget.info.videoId,
      flags: const YoutubePlayerFlags(
        autoPlay: true,
        mute: false,
        // Ajusta la UI de controles para transmisiones en vivo (sin
        // barra de progreso tradicional).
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
    return YoutubePlayerBuilder(
      player: YoutubePlayer(
        controller: _controller,
        aspectRatio: 16 / 9,
        showVideoProgressIndicator: false,
        progressIndicatorColor: Theme.of(context).colorScheme.primary,
      ),
      builder: (context, player) {
        return Scaffold(
          appBar: AppBar(title: const Text('Transmision en vivo')),
          body: SafeArea(
            child: ResponsiveBuilder(
              builder: (context, screenSize) {
                final details = _LiveDetails(info: widget.info);

                if (screenSize == ScreenSize.tablet) {
                  // En tablet, video a la izquierda y detalles a la
                  // derecha en vez de apilar todo en una sola columna.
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

                return SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      player,
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: details,
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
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
              'EN DIRECTO 3',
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
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: child,
      ),
    );
  }
}

class _StatusMessage extends StatelessWidget {
  const _StatusMessage({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final iconSize = responsiveValue<double>(context, phone: 48, tablet: 64);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: iconSize, color: Theme.of(context).colorScheme.outline),
        const SizedBox(height: 16),
        Text(
          text,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyLarge,
        ),
      ],
    );
  }
}
