/// Estado de la radio tal como lo ve la UI.
///
/// Se calcula en `RadioAudioHandler` a partir de lo que el usuario
/// pidio (reproducir / pausar / detener) y de lo que realmente esta
/// haciendo el reproductor (conectando, sonando, error).
enum RadioStatus {
  /// Conectando con el stream, o recargando tras un corte.
  connecting,

  /// Conectada y sonando ("EN VIVO").
  playing,

  /// Pausada por el usuario (o por una interrupcion del sistema).
  paused,

  /// Detenida: no hay conexion abierta ni notificacion multimedia.
  stopped,

  /// No se pudo conectar, o el servidor corto la transmision.
  error,
}
