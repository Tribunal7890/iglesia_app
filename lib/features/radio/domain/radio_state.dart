import 'radio_status.dart';

/// Estado completo de la radio para la UI: ademas del estado general,
/// en que servidor esta y si el contenido permite adelantar/retroceder.
class RadioState {
  const RadioState({
    required this.status,
    this.serverNumber = 0,
    this.serverCount = 0,
    this.canSeek = false,
    this.message,
  });

  final RadioStatus status;

  /// Servidor (1, 2, 3...) que se esta probando o esta sonando. 0 = todavia
  /// no se eligio ninguno.
  final int serverNumber;

  /// Cantidad de URLs configuradas.
  final int serverCount;

  /// `true` solo si el contenido tiene duracion conocida (audio grabado).
  /// Una transmision en vivo NO la tiene, y por eso no se puede adelantar
  /// ni retroceder: no hay un "antes" que el servidor conserve.
  final bool canSeek;

  /// Texto para el usuario cuando `status == error`.
  final String? message;

  bool get isLive => !canSeek;

  static const RadioState stopped = RadioState(status: RadioStatus.stopped);

  @override
  bool operator ==(Object other) =>
      other is RadioState &&
      other.status == status &&
      other.serverNumber == serverNumber &&
      other.serverCount == serverCount &&
      other.canSeek == canSeek &&
      other.message == message;

  @override
  int get hashCode =>
      Object.hash(status, serverNumber, serverCount, canSeek, message);
}

/// Posicion de reproduccion. En vivo, `position` es el tiempo que se lleva
/// escuchando y `duration` es `null` (no hay duracion real).
class RadioPosition {
  const RadioPosition({required this.position, this.duration});

  final Duration position;
  final Duration? duration;
}
