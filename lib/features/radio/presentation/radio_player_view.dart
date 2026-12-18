import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../application/radio_providers.dart';
import '../domain/radio_state.dart';
import '../domain/radio_status.dart';

/// Reproductor de la Radio: nombre de la emisora, estado y controles.
///
/// Los controles se ajustan a lo que el contenido REALMENTE permite:
/// - En vivo (lo normal): Reproducir/Pausar, Detener y el tiempo que se
///   lleva escuchando. NO hay barra de progreso ni adelantar/retroceder,
///   porque una transmision en directo no tiene duracion ni "pasado" que
///   el servidor conserve; mostrarlas seria enganoso.
/// - Audio grabado (solo si alguna URL apunta a un archivo con duracion
///   conocida): aparece una barra real y los botones de -10 s / +10 s.
///
/// La reproduccion en si no vive en este widget: la maneja
/// `RadioAudioHandler`, que sigue sonando aunque esta pantalla se cierre.
class RadioPlayerView extends ConsumerWidget {
  const RadioPlayerView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final state = ref.watch(radioStateProvider).valueOrNull ?? RadioState.stopped;
    final controller = ref.read(radioControllerProvider);

    final active = state.status == RadioStatus.playing ||
        state.status == RadioStatus.paused;
    final showSeekButtons = active && state.canSeek;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircleAvatar(
                radius: 36,
                backgroundColor: theme.colorScheme.primaryContainer,
                child: Icon(
                  Icons.radio,
                  size: 36,
                  color: theme.colorScheme.onPrimaryContainer,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                AppConstants.radioStationName,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              _StatusLine(state: state),
              if (active) ...[
                const SizedBox(height: 12),
                _PlaybackBar(canSeek: state.canSeek),
              ],
              const SizedBox(height: 16),
              Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (showSeekButtons)
                    IconButton(
                      tooltip: 'Retroceder 10 segundos',
                      icon: const Icon(Icons.replay_10),
                      onPressed: () =>
                          controller.seekBy(const Duration(seconds: -10)),
                    ),
                  _PrimaryButton(
                    status: state.status,
                    onPlay: controller.play,
                    onPause: controller.pause,
                  ),
                  if (showSeekButtons)
                    IconButton(
                      tooltip: 'Adelantar 10 segundos',
                      icon: const Icon(Icons.forward_10),
                      onPressed: () =>
                          controller.seekBy(const Duration(seconds: 10)),
                    ),
                  OutlinedButton.icon(
                    onPressed: state.status == RadioStatus.stopped
                        ? null
                        : controller.stop,
                    icon: const Icon(Icons.stop),
                    label: const Text('Detener'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PrimaryButton extends StatelessWidget {
  const _PrimaryButton({
    required this.status,
    required this.onPlay,
    required this.onPause,
  });

  final RadioStatus status;
  final VoidCallback onPlay;
  final VoidCallback onPause;

  @override
  Widget build(BuildContext context) {
    switch (status) {
      case RadioStatus.playing:
        return FilledButton.icon(
          onPressed: onPause,
          icon: const Icon(Icons.pause),
          label: const Text('Pausar'),
        );
      case RadioStatus.connecting:
        return FilledButton.icon(
          onPressed: null,
          icon: const SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          label: const Text('Conectando...'),
        );
      case RadioStatus.paused:
      case RadioStatus.stopped:
      case RadioStatus.error:
        return FilledButton.icon(
          onPressed: onPlay,
          icon: const Icon(Icons.play_arrow),
          label: Text(
            status == RadioStatus.error ? 'Reintentar' : 'Reproducir',
          ),
        );
    }
  }
}

class _StatusLine extends StatelessWidget {
  const _StatusLine({required this.state});

  final RadioState state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.outline;
    final multiServer = state.serverCount > 1;

    switch (state.status) {
      case RadioStatus.playing:
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (state.isLive)
              // "EN VIVO" solo una vez conectada y sonando.
              Row(
                mainAxisSize: MainAxisSize.min,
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
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: theme.colorScheme.error,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              )
            else
              Text('Reproduciendo', style: theme.textTheme.labelLarge),
            // Solo se avisa cuando NO es el servidor principal.
            if (multiServer && state.serverNumber > 1)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  'Servidor alternativo ${state.serverNumber} de ${state.serverCount}',
                  style: theme.textTheme.bodySmall?.copyWith(color: muted),
                ),
              ),
          ],
        );
      case RadioStatus.connecting:
        final detail = (multiServer && state.serverNumber > 0)
            ? 'Conectando (servidor ${state.serverNumber} de ${state.serverCount})...'
            : 'Conectando...';
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(
              width: 14,
              height: 14,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(detail, style: theme.textTheme.bodyMedium),
            ),
          ],
        );
      case RadioStatus.paused:
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.pause_circle_outline, size: 18, color: muted),
            const SizedBox(width: 6),
            Text(
              'En pausa',
              style: theme.textTheme.bodyMedium?.copyWith(color: muted),
            ),
          ],
        );
      case RadioStatus.stopped:
        return Text(
          'Detenida',
          style: theme.textTheme.bodyMedium?.copyWith(color: muted),
        );
      case RadioStatus.error:
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline, size: 18, color: theme.colorScheme.error),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                state.message ??
                    'No se pudo conectar. Tocá Reintentar para volver a probar.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium,
              ),
            ),
          ],
        );
    }
  }
}

/// Barra de reproduccion. Se muestra SOLO mientras suena o esta en pausa, y
/// su contenido depende de lo que el audio permite:
/// - en vivo: unicamente el tiempo que se lleva escuchando (no hay
///   progreso que mostrar);
/// - grabado: barra real con posicion y duracion, y se puede arrastrar.
class _PlaybackBar extends ConsumerStatefulWidget {
  const _PlaybackBar({required this.canSeek});

  final bool canSeek;

  @override
  ConsumerState<_PlaybackBar> createState() => _PlaybackBarState();
}

class _PlaybackBarState extends ConsumerState<_PlaybackBar> {
  /// Valor mientras el usuario arrastra (para que la barra no "salte" con
  /// las actualizaciones de posicion).
  double? _dragValue;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.outline;
    final position = ref.watch(radioPositionProvider).valueOrNull ??
        const RadioPosition(position: Duration.zero);
    final duration = position.duration;

    if (!widget.canSeek || duration == null || duration.inMilliseconds <= 0) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.timer_outlined, size: 16, color: muted),
          const SizedBox(width: 6),
          Text(
            'Escuchando hace ${_format(position.position)}',
            style: theme.textTheme.bodySmall?.copyWith(color: muted),
          ),
        ],
      );
    }

    final maxMs = duration.inMilliseconds.toDouble();
    final raw = _dragValue ?? position.position.inMilliseconds.toDouble();
    final value = raw < 0 ? 0.0 : (raw > maxMs ? maxMs : raw);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Slider(
          value: value,
          max: maxMs,
          onChanged: (v) => setState(() => _dragValue = v),
          onChangeEnd: (v) async {
            await ref
                .read(radioControllerProvider)
                .seekTo(Duration(milliseconds: v.round()));
            if (mounted) setState(() => _dragValue = null);
          },
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _format(Duration(milliseconds: value.round())),
                style: theme.textTheme.bodySmall?.copyWith(color: muted),
              ),
              Text(
                _format(duration),
                style: theme.textTheme.bodySmall?.copyWith(color: muted),
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _format(Duration d) {
    String two(int n) => n.toString().padLeft(2, '0');
    final h = d.inHours;
    final m = d.inMinutes.remainder(60);
    final s = d.inSeconds.remainder(60);
    return h > 0 ? '$h:${two(m)}:${two(s)}' : '${two(m)}:${two(s)}';
  }
}
