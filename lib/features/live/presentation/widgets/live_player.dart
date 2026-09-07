import 'package:flutter/material.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';

/// Reproductor de YouTube embebido, en modo normal (no pantalla completa;
/// eso se agrega en el siguiente paso).
///
/// Usa `youtube_player_flutter`, que internamente se apoya en
/// `flutter_inappwebview` (no en `webview_flutter`), evitando el problema
/// de origen/referrer que causaba el error 152-4.
///
/// Se crea un [YoutubePlayerController] por `videoId` (el padre debe usar
/// `key: ValueKey(videoId)` para que Flutter reconstruya este widget, y no
/// solo actualice sus props, cuando cambia el video).
class LivePlayer extends StatefulWidget {
  const LivePlayer({super.key, required this.videoId});

  final String videoId;

  @override
  State<LivePlayer> createState() => _LivePlayerState();
}

class _LivePlayerState extends State<LivePlayer> {
  late final YoutubePlayerController _controller;

  @override
  void initState() {
    super.initState();
    _controller = YoutubePlayerController(
      initialVideoId: widget.videoId,
      flags: const YoutubePlayerFlags(
        autoPlay: true,
        mute: false,
        // Le indica al paquete que es un Live: ajusta la UI de controles
        // (sin barra de progreso tradicional, por ejemplo).
        isLive: true,
      ),
    );
  }

  @override
  void dispose() {
    // Libera el controlador y su WebView interno. Importante en
    // dispositivos de bajos recursos para no dejar reproductores
    // "fantasma" en memoria.
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return YoutubePlayer(
      controller: _controller,
      aspectRatio: 16 / 9,
      showVideoProgressIndicator: false,
      progressIndicatorColor: Theme.of(context).colorScheme.primary,
    );
  }
}
