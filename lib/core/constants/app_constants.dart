/// Constantes globales de la aplicacion.
///
/// Mantener este archivo simple: solo valores que se reutilizan
/// en varias features. Evitar convertirlo en un "cajon de sastre".
class AppConstants {
  AppConstants._();

  // --- Info de la iglesia: valores de reserva mientras carga o si
  // settings/church todavia no existe en Firestore (ver
  // churchSettingsProvider). No son la fuente de verdad una vez que el
  // administrador configura la iglesia desde el panel (Etapa 4).
  static const String churchName = 'Nombre de la Iglesia';
  static const String churchSlogan = 'Iglesia Cristiana';
  static const String welcomeMessage = 'Bienvenidos a nuestra iglesia';
  static const String loadingMessage = '¡Bienvenido!';
  static const String welcomeMessageSplash = '"Estamos muy contentos\nde que estés aquí"';

  // --- Firestore ---
  static const String liveCollection = 'live';
  static const String liveDocId = 'current'; // documento unico con el estado actual del live

  // --- Notificaciones ---
  static const String fcmTopicLive = 'live_notifications';

  // --- Preferencias locales ---
  static const String themeModePrefsKey = 'theme_mode';
  static const String logoUrl = "assets/images/logo.jpeg";
}
