import 'package:flutter/material.dart';
import 'package:iglesia_app/core/theme/app_theme.dart';
import 'package:iglesia_app/core/constants/app_constants.dart';
import 'package:iglesia_app/core/responsive/breakpoints.dart';
import '../../../live/domain/live_info.dart';

/// Layout responsive del Live activo: video + botones (play/pause,
/// pantalla completa) + detalles, lado a lado en tablet, apilados en
/// telefono. Recibe `player`, `playPauseButton` (ambos ya construidos
/// por `MainScreen`, que es quien tiene el `controller`) y
/// `onFullScreenPressed` (una funcion, no el controller) -- este
/// widget no crea ni conoce el `YoutubePlayerController` en ningun
/// momento.
///
/// `onFullScreenPressed` dispara la pantalla completa PROPIA (no el
/// `toggleFullScreenMode()` del paquete): esa entra en fullscreen solo
/// si el dispositivo rota fisicamente, y con el bloqueo de rotacion
/// activado nunca llega a mostrarse. Ver el comentario en
/// `main_screen.dart` para el detalle completo. El boton interno del
/// reproductor (dentro de `player`) sigue usando el mecanismo del
/// paquete tal cual, sin tocarlo.
class LiveActiveSlot extends StatelessWidget {
  const LiveActiveSlot({
    super.key,
    required this.player,
    required this.info,
    required this.onFullScreenPressed,
    required this.playPauseButton,
  });

  final Widget player;
  final LiveInfo info;
  final VoidCallback onFullScreenPressed;
  final Widget playPauseButton;

  @override
  Widget build(BuildContext context) {
    final details = _LiveDetails(info: info);
    final theme = Theme.of(context);
    final controls = Row(
      children: [
        Expanded(flex: 2, child: playPauseButton),
        const SizedBox(width: 12),
        Expanded(
            flex: 4, child: _FullScreenButton(onPressed: onFullScreenPressed)),
      ],
    );

    return ResponsiveBuilder(
      builder: (context, screenSize) {
        if (screenSize == ScreenSize.tablet) {
          return Container(
            margin: const EdgeInsets.all(16),
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainer,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: theme.colorScheme.onSurfaceVariant.withOpacity(0.30),
              ),
              boxShadow: [
                BoxShadow(
                  color: theme.colorScheme.shadow.withOpacity(0.22),
                  blurRadius: 8,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // VIDEO
                Expanded(
                  flex: 3,
                  child: player,
                ),

                // INFORMACIÓN + BOTÓN
                Expanded(
                  flex: 2,
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        controls,
                        // const SizedBox(height: 16),
                        details,
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        }

        return Container(
          margin: const EdgeInsets.all(12),
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainer,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
                color: theme.colorScheme.onSurfaceVariant.withOpacity(0.30)),
            boxShadow: [
              BoxShadow(
                color: AppColorsDark.background.withOpacity(0.22),
                blurRadius: 8,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.all(12),
                child: details,
              ),
              player,
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
                child: controls,
              ),
            ],
          ),
        );
      },
    );
  }
}

class _FullScreenButton extends StatelessWidget {
  const _FullScreenButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ElevatedButton.icon(
        onPressed: onPressed,
        icon: const Icon(Icons.fullscreen),
        label: const Text('Pantalla Completa'),
        style: ElevatedButton.styleFrom(
          backgroundColor: theme.colorScheme.secondaryFixed,
          foregroundColor: theme.colorScheme.onSecondaryFixed,
          padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ));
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
        Container(
          padding: const EdgeInsets.symmetric(vertical: 0, horizontal: 5),
          decoration: BoxDecoration(
            color: AppColors.liveRed,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: theme.colorScheme.onSurfaceVariant.withOpacity(0.30),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: theme.colorScheme.onPrimary,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                ' EN DIRECTO',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onPrimary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        // const SizedBox(height: 8),
        // Text(
        //   (info.title.isNotEmpty ? info.title : AppConstants.welcomeMessage),
        //   // .toUpperCase(),
        //   style: theme.textTheme.titleMedium?.copyWith(
        //     color: theme.colorScheme.onSurface,
        //     fontWeight: FontWeight.w600,
        //     // fontFamily: 'Serif'
        //   ),
        // ),
      ],
    );
  }
}
