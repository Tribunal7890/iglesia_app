import '../../../core/constants/app_constants.dart';
import 'radio_audio_handler.dart';

/// Fachada sencilla sobre `RadioAudioHandler`, pensada para usar desde la
/// UI y desde el cambio Radio/TV.
///
/// El handler puede ser `null` si el servicio de audio de Android no se
/// pudo iniciar (por ejemplo, falta configuracion en AndroidManifest.xml).
/// En ese caso la app sigue funcionando; solo la radio queda en error.
class RadioController {
  RadioController(this._handler, Future<List<String>> Function() resolveUrls) {
    // El handler pide las URLs en cada conexion, incluso cuando la orden de
    // reproducir llega desde la notificacion o un auricular (sin pasar por
    // la UI). Asi siempre usa la configuracion mas reciente de Firestore.
    _handler?.urlResolver = resolveUrls;
  }

  final RadioAudioHandler? _handler;

  Future<void> play() async {
    await _handler?.startStream(title: AppConstants.radioStationName);
  }

  Future<void> pause() async {
    await _handler?.pause();
  }

  Future<void> stop() async {
    await _handler?.stop();
  }

  /// Solo tiene efecto con audio grabado (duracion conocida). En vivo no
  /// hace nada: no hay forma de retroceder una transmision en directo.
  Future<void> seekBy(Duration delta) async {
    await _handler?.seekBy(delta);
  }

  Future<void> seekTo(Duration position) async {
    await _handler?.seek(position);
  }

  /// Al pasar a TV: apaga la radio por completo (cierra la conexion y
  /// quita la notificacion) y ademas la BLOQUEA, para que nada pueda
  /// volver a encenderla mientras TV este activa.
  Future<void> stopForTv() async {
    final handler = _handler;
    if (handler == null) return;
    handler.playbackAllowed = false;
    await handler.stop();
  }

  /// Al volver a RADIO: desbloquea y reproduce.
  Future<void> startForRadio() async {
    final handler = _handler;
    if (handler == null) return;
    handler.playbackAllowed = true;
    await play();
  }
}
