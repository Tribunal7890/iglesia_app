import 'package:flutter/material.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

/// Reproductor de YouTube embebido, en modo normal (no pantalla completa;
/// eso se agrega en el siguiente paso).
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
      params: const YoutubePlayerParams(
        showControls: true,
        showFullscreenButton: true,
        mute: false,
        strictRelatedVideos: true,
      ),
    )..loadVideoById(videoId: widget.videoId);
  }

  @override
  void dispose() {
    // Libera los recursos del WebView interno. Importante en dispositivos
    // de bajos recursos para no dejar reproductores "fantasma" en memoria.
    _controller.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 16 / 9,
      child: YoutubePlayer(controller: _controller),
    );
  }
}
