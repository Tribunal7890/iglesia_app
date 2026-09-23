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
            onFullScreenPressed: _controller.toggleFullScreenMode,
          ),
          index: widget.index,
          onDestinationSelected: widget.onDestinationSelected,
        );
      },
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
