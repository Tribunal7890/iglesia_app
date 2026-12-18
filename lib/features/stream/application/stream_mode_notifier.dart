import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../radio/application/radio_controller.dart';
import '../../radio/application/radio_providers.dart';
import '../domain/stream_mode.dart';

/// Decide si se esta en RADIO o en TV, y garantiza que nunca suenen las
/// dos a la vez. El ORDEN de cada cambio es lo importante:
///
/// RADIO -> TV
///   1. se apaga la radio por completo (conexion cerrada, notificacion
///      multimedia quitada) y se la bloquea;
///   2. recien despues cambia el modo, y la UI carga YouTube.
///
/// TV -> RADIO
///   1. cambia el modo: la UI descarta el reproductor de YouTube (se
///      libera el WebView y deja de consumir datos);
///   2. se espera a que ese frame termine (YouTube ya no esta);
///   3. recien entonces se desbloquea y arranca la radio.
class StreamModeNotifier extends StateNotifier<StreamMode> {
  StreamModeNotifier(this._radio) : super(StreamMode.radio);

  final RadioController _radio;
  bool _switching = false;

  Future<void> select(StreamMode mode) async {
    if (_switching || mode == state) return;
    _switching = true;
    try {
      switch (mode) {
        case StreamMode.tv:
          await _radio.stopForTv();
          state = StreamMode.tv;
        case StreamMode.radio:
          state = StreamMode.radio;
          await SchedulerBinding.instance.endOfFrame;
          await _radio.startForRadio();
      }
    } finally {
      _switching = false;
    }
  }
}

final streamModeProvider =
    StateNotifierProvider<StreamModeNotifier, StreamMode>((ref) {
  return StreamModeNotifier(ref.watch(radioControllerProvider));
});
