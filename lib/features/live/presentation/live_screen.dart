import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/responsive/breakpoints.dart';
import '../application/live_providers.dart';
import '../domain/live_info.dart';
import '../domain/live_state.dart';
import 'widgets/live_player.dart';

/// Pantalla del Live.
///
/// Consume [liveStateProvider] y muestra uno de los 4 estados posibles.
/// Todavia no incluye el modo pantalla completa (siguiente paso).
class LiveScreen extends ConsumerWidget {
  const LiveScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(liveStateProvider);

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
          LiveActive(:final info) => _LiveActiveView(info: info),
        },
      ),
    );
  }
}

class _LiveActiveView extends StatelessWidget {
  const _LiveActiveView({required this.info});

  final LiveInfo info;

  @override
  Widget build(BuildContext context) {
    return ResponsiveBuilder(
      builder: (context, screenSize) {
        final player = LivePlayer(
          key: ValueKey(info.videoId),
          videoId: info.videoId,
        );
        final details = _LiveDetails(info: info);

        if (screenSize == ScreenSize.tablet) {
          // En tablet, video a la izquierda y detalles a la derecha en
          // vez de apilar todo en una sola columna angosta.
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
