import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';

import '../../../core/widgets/app_bottom_navigation.dart';
import '../../../core/widgets/church_app_bar.dart';
import '../../home/presentation/home_screen.dart';
import '../../home/presentation/widgets/live_active_slot.dart';
import '../../home/presentation/widgets/live_status_placeholder.dart';
import '../../live/application/live_providers.dart';
import '../../live/domain/live_info.dart';
import '../../live/domain/live_state.dart';
import '../../privacy/presentation/privacy_policy_screen.dart';
import '../../settings/presentation/settings_screen.dart';
import '../../social/presentation/social_screen.dart';

/// Contenedor principal de la app.
///
/// IMPORTANTE sobre la pantalla completa del Live: `YoutubePlayerBuilder`
/// tiene que envolver el `Scaffold` COMPLETO (AppBar + body + bottom
/// nav), no solo el contenido de la pestaña Home. El paquete
/// `youtube_player_flutter` solo puede "crecer" hasta pantalla completa
/// dentro de lo que le deja su propio contenedor — si ese contenedor es
/// solo el body de una pestaña, el AppBar y el NavigationBar de afuera
/// nunca se ocultan. Por eso este widget (y no HomeScreen) es quien
/// decide si hay que envolver todo en YoutubePlayerBuilder.
class MainScreen extends ConsumerStatefulWidget {
  const MainScreen({super.key});

  @override
  ConsumerState<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends ConsumerState<MainScreen> {
  int _index = 0;

  void _onDestinationSelected(int index) => setState(() => _index = index);

  @override
  Widget build(BuildContext context) {
    final liveState = ref.watch(liveStateProvider);

    if (liveState is LiveActive) {
      // key: si cambia el video (nuevo Live), se reconstruye el
      // controller en vez de reutilizar uno apuntando al video anterior.
      return _MainScreenWithLivePlayer(
        key: ValueKey(liveState.info.videoId),
        info: liveState.info,
        index: _index,
        onDestinationSelected: _onDestinationSelected,
      );
    }

    return _MainShell(
      liveSlot: LiveStatusPlaceholder(state: liveState),
      index: _index,
      onDestinationSelected: _onDestinationSelected,
    );
  }
}

/// Crea y libera el YoutubePlayerController, y envuelve el Scaffold
/// completo en YoutubePlayerBuilder (ver el porque en el comentario de
/// arriba).
class _MainScreenWithLivePlayer extends StatefulWidget {
  const _MainScreenWithLivePlayer({
    super.key,
    required this.info,
    required this.index,
    required this.onDestinationSelected,
  });

  final LiveInfo info;
  final int index;
  final ValueChanged<int> onDestinationSelected;

  @override
  State<_MainScreenWithLivePlayer> createState() =>
      _MainScreenWithLivePlayerState();
}

class _MainScreenWithLivePlayerState extends State<_MainScreenWithLivePlayer> {
  late final YoutubePlayerController _controller;

  /// Pantalla completa PROPIA, controlada por nuestro boton debajo del
  /// video -- independiente del mecanismo interno de
  /// `youtube_player_flutter` (`controller.toggleFullScreenMode()`,
  /// usado por el boton interno del reproductor). Ese mecanismo depende
  /// de que el dispositivo rote FISICAMENTE (usa un `OrientationBuilder`
  /// interno); si el bloqueo de rotacion esta activo, nunca llega a
  /// mostrarse aunque el estado interno cambie. Esta bandera evita esa
  /// dependencia: la pantalla completa se arma a mano, funciona este
  /// bloqueada la rotacion o no.
  bool _manualFullScreen = false;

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

  void _enterManualFullScreen() {
    setState(() => _manualFullScreen = true);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    // Solo se permite horizontal (sin portraitUp en la lista): asi
    // Android esta obligado a rotar a landscape para esta pantalla,
    // sin importar si el usuario tiene el "Giro automatico" del
    // sistema desactivado -- pedir una orientacion especifica desde la
    // app es un mecanismo distinto al del sensor de rotacion
    // automatica, y Android lo respeta igual.
    SystemChrome.setPreferredOrientations(const [
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
  }

  void _exitManualFullScreen() {
    setState(() => _manualFullScreen = false);
    SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.manual,
      overlays: SystemUiOverlay.values,
    );
    SystemChrome.setPreferredOrientations(DeviceOrientation.values);
  }

  @override
  Widget build(BuildContext context) {
    if (_manualFullScreen) {
      return _ManualFullScreenPlayer(
        controller: _controller,
        onExit: _exitManualFullScreen,
      );
    }

    return YoutubePlayerBuilder(
      // `onExitFullScreen` es el callback que expone el propio paquete
      // para este momento exacto, y se dispara sin importar COMO se
      // sale de pantalla completa (boton del reproductor, gesto de
      // back, o boton fisico de back) -- a diferencia de escuchar
      // `controller.value.isFullScreen` a mano (lo que se probo antes
      // y no cubria la salida por back del sistema, porque ese camino
      // no siempre actualiza ese valor).
      onExitFullScreen: () {
        SystemChrome.setEnabledSystemUIMode(
          SystemUiMode.manual,
          overlays: SystemUiOverlay.values,
        );
        SystemChrome.setPreferredOrientations(DeviceOrientation.values);
      },
      player: YoutubePlayer(
        controller: _controller,
        aspectRatio: 16 / 9,
        showVideoProgressIndicator: false,
        progressIndicatorColor: Theme.of(context).colorScheme.primary,
      ),
      builder: (context, player) {
        return _MainShell(
          liveSlot: LiveActiveSlot(
            player: player,
            info: widget.info,
            // Nuestro boton entra a la pantalla completa PROPIA (de
            // abajo), no al `toggleFullScreenMode()` del paquete --
            // asi funciona con el bloqueo de rotacion activado. El
            // boton interno del reproductor (dentro de `player`) sigue
            // usando el mecanismo del paquete tal cual, sin tocarlo.
            onFullScreenPressed: _enterManualFullScreen,
            playPauseButton: _PlayPauseButton(controller: _controller),
          ),
          index: widget.index,
          onDestinationSelected: widget.onDestinationSelected,
        );
      },
    );
  }
}

/// Boton de play/pause. Es un widget aparte (no logica suelta en
/// `LiveActiveSlot`) porque necesita escuchar al `controller` para
/// saber que icono mostrar -- pero sigue sin crear ni ser dueño del
/// controller, solo lo escucha. Se construye aca (donde el controller
/// ya existe) y se pasa ya armado hacia abajo, igual que `player`.
class _PlayPauseButton extends StatelessWidget {
  const _PlayPauseButton({required this.controller});

  final YoutubePlayerController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ValueListenableBuilder<YoutubePlayerValue>(
      valueListenable: controller,
      builder: (context, value, _) {
        final isPlaying = value.isPlaying;
        return ElevatedButton.icon(
          onPressed: () {
            if (isPlaying) {
              controller.pause();
            } else {
              controller.play();
            }
          },
          icon: Icon(isPlaying ? Icons.pause : Icons.play_arrow),
          label: Text(isPlaying ? 'Pausar' : 'Play'),
          style: ElevatedButton.styleFrom(
            backgroundColor: theme.colorScheme.secondary,
            foregroundColor: theme.colorScheme.onSecondaryFixed,
            padding: const EdgeInsets.symmetric(vertical: 9),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
      },
    );
  }
}

/// Variante compacta (solo icono, blanco) del boton de play/pause, para
/// mostrar sobre el fondo negro de la pantalla completa propia -- ahi
/// un `ElevatedButton` con texto no pega visualmente junto al boton de
/// salir, que ya es un `IconButton` blanco. Misma logica reactiva que
/// `_PlayPauseButton`, solo cambia como se dibuja.
class _PlayPauseIconButton extends StatelessWidget {
  const _PlayPauseIconButton({required this.controller});

  final YoutubePlayerController controller;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<YoutubePlayerValue>(
      valueListenable: controller,
      builder: (context, value, _) {
        final isPlaying = value.isPlaying;
        return IconButton(
          icon: Icon(
            isPlaying ? Icons.pause : Icons.play_arrow,
            color: Colors.white,
          ),
          tooltip: isPlaying ? 'Pausar' : 'Reproducir',
          onPressed: () => isPlaying ? controller.pause() : controller.play(),
        );
      },
    );
  }
}

/// Pantalla completa propia: solo el reproductor, sin AppBar ni
/// NavigationBar, con las barras del sistema ocultas. No crea un
/// controller nuevo -- reutiliza el mismo `controller` que ya existia
/// (un segundo `YoutubePlayer` apuntando al mismo controller es valido
/// y normal; no es un reproductor "duplicado", solo otra vista de el).
class _ManualFullScreenPlayer extends StatefulWidget {
  const _ManualFullScreenPlayer({required this.controller, required this.onExit});

  final YoutubePlayerController controller;
  final VoidCallback onExit;

  @override
  State<_ManualFullScreenPlayer> createState() => _ManualFullScreenPlayerState();
}

class _ManualFullScreenPlayerState extends State<_ManualFullScreenPlayer> {
  /// Girar el video visualmente (`Transform.rotate`) es costoso para un
  /// reproductor basado en WebView -- Flutter pasa esa vista nativa a
  /// un modo de renderizado mucho mas lento apenas se envuelve en un
  /// Transform. Por eso NO se activa solo apenas el sistema no rota:
  /// queda como una eleccion explicita del usuario (boton de abajo),
  /// asi nadie paga ese costo de rendimiento sin pedirlo.
  bool _forceRotatedView = false;

  @override
  Widget build(BuildContext context) {
    final videoPlayer = YoutubePlayer(
      controller: widget.controller,
      showVideoProgressIndicator: false,
    );

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) widget.onExit();
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        body: SafeArea(
          child: Stack(
            children: [
              Center(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final screenSize = MediaQuery.sizeOf(context);
                    final isPhysicallyLandscape =
                        screenSize.width > screenSize.height;

                    final video = AspectRatio(
                      aspectRatio: 16 / 9,
                      child: videoPlayer,
                    );

                    if (isPhysicallyLandscape || !_forceRotatedView) {
                      // Camino rapido (sin Transform): se usa siempre
                      // que el dispositivo ya este en horizontal de
                      // verdad, Y tambien por defecto cuando sigue en
                      // vertical -- en ese caso el video se ve mas
                      // chico (no ocupa todo el ancho), pero sin
                      // ningun costo extra de rendimiento.
                      return video;
                    }

                    // Solo llega aca si el usuario toco "Ver en
                    // horizontal" a pesar de que el dispositivo sigue
                    // fisicamente en vertical.
                    return Transform.rotate(
                      angle: math.pi / 2,
                      child: SizedBox(
                        width: screenSize.height,
                        height: screenSize.width,
                        child: video,
                      ),
                    );
                  },
                ),
              ),
              // Boton "Ver en horizontal": solo aparece cuando tiene
              // sentido (dispositivo en vertical, sin usarlo todavia).
              Builder(
                builder: (context) {
                  final screenSize = MediaQuery.sizeOf(context);
                  final isPhysicallyLandscape =
                      screenSize.width > screenSize.height;
                  if (isPhysicallyLandscape || _forceRotatedView) {
                    return const SizedBox.shrink();
                  }
                  return Positioned(
                    bottom: 16,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: TextButton.icon(
                        onPressed: () => setState(() => _forceRotatedView = true),
                        style: TextButton.styleFrom(
                          backgroundColor: Colors.black54,
                          foregroundColor: Colors.white,
                        ),
                        icon: const Icon(Icons.screen_rotation),
                        label: const Text('Ver en horizontal'),
                      ),
                    ),
                  );
                },
              ),
              Positioned(
                top: 8,
                right: 8,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _PlayPauseIconButton(controller: widget.controller),
                    const SizedBox(width: 8),
                    IconButton(
                      icon: const Icon(Icons.fullscreen_exit, color: Colors.white),
                      tooltip: 'Salir de pantalla completa',
                      onPressed: widget.onExit,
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

/// El Scaffold real: ChurchAppBar + IndexedStack (4 pestañas) +
/// AppBottomNavigation. `liveSlot` es lo unico que cambia segun si hay
/// Live activo o no; se lo pasa a `HomeScreen`.
///
/// Se usa `IndexedStack` (no `Navigator`/rutas por pestaña) para que el
/// estado de cada pantalla se preserve al cambiar de pestaña. La unica
/// excepcion es cuando el Live pasa de inactivo a activo (o viceversa):
/// ahi este widget se reconstruye entero (para que YoutubePlayerBuilder
/// pueda envolverlo), asi que las otras 3 pestañas pierden su estado en
/// ese momento puntual — es un costo aceptado a cambio de que la
/// pantalla completa funcione correctamente.
class _MainShell extends StatelessWidget {
  const _MainShell({
    required this.liveSlot,
    required this.index,
    required this.onDestinationSelected,
  });

  final Widget liveSlot;
  final int index;
  final ValueChanged<int> onDestinationSelected;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const ChurchAppBar(),
      body: IndexedStack(
        index: index,
        children: [
          HomeScreen(liveSlot: liveSlot),
          const SocialScreen(),
          const PrivacyPolicyScreen(),
          const SettingsScreen(),
        ],
      ),
      bottomNavigationBar: AppBottomNavigation(
        currentIndex: index,
        onDestinationSelected: onDestinationSelected,
      ),
    );
  }
}
