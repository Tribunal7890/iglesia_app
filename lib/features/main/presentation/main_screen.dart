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
import '../../radio/presentation/radio_player_view.dart';
import '../../settings/presentation/settings_screen.dart';
import '../../social/presentation/social_screen.dart';
import '../../stream/application/stream_mode_notifier.dart';
import '../../stream/domain/stream_mode.dart';
import '../../stream/presentation/stream_section.dart';

/// Contenedor principal de la app.
///
/// RADIO / TV (ahorro de datos y exclusividad):
/// - En modo RADIO (el predeterminado) no se crea el reproductor de
///   YouTube NI se escucha el estado del Live en Firestore: lo unico que
///   se descarga es el audio de la radio.
/// - YouTube solo existe mientras el modo sea TV y haya un Live activo.
///   Al volver a RADIO este widget se descarta y el WebView se libera.
/// - El orden de los cambios (primero se apaga uno, despues arranca el
///   otro) lo garantiza `StreamModeNotifier`.
///
/// Pantalla completa de YouTube: `YoutubePlayerBuilder` envuelve el
/// `Scaffold` COMPLETO (AppBar + body + bottom nav), no solo una
/// pestaña, para que al entrar en pantalla completa se oculten tambien
/// el AppBar y el NavigationBar. Se usa el comportamiento normal del
/// paquete: no se fuerza ni se vigila la orientacion desde la app.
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
    final mode = ref.watch(streamModeProvider);

    if (mode == StreamMode.radio) {
      // Sin ref.watch(liveStateProvider): en modo radio no se abre ni la
      // escucha de Firestore del Live, y por supuesto no se carga YouTube.
      return _MainShell(
        liveSlot: const StreamSection(child: RadioPlayerView()),
        index: _index,
        onDestinationSelected: _onDestinationSelected,
      );
    }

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
      liveSlot: StreamSection(child: LiveStatusPlaceholder(state: liveState)),
      index: _index,
      onDestinationSelected: _onDestinationSelected,
    );
  }
}

/// Crea y libera el YoutubePlayerController, y envuelve el Scaffold
/// completo en YoutubePlayerBuilder (ver el porque arriba). Solo se
/// construye en modo TV con un Live activo.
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
    return YoutubePlayerBuilder(
      // Se ejecuta UNA vez, al salir de pantalla completa (no hay ningun
      // listener ni timer corriendo durante la reproduccion). Es lo que
      // hace que reaparezcan la barra de estado y de navegacion del
      // sistema, y que la app pueda volver a rotar con normalidad. Se
      // dispara sin importar como se salga (boton del reproductor, gesto
      // o boton fisico de atras).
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
          liveSlot: StreamSection(
            child: LiveActiveSlot(player: player, info: widget.info),
          ),
          index: widget.index,
          onDestinationSelected: widget.onDestinationSelected,
        );
      },
    );
  }
}

/// El Scaffold real: ChurchAppBar + IndexedStack (3 pestañas: Inicio,
/// Redes, Configuracion) + AppBottomNavigation. `liveSlot` es lo unico
/// que cambia segun el modo (radio, live activo, sin live); se le pasa a
/// `HomeScreen`. Privacidad ya no es una pestaña: se abre desde
/// Configuracion.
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
