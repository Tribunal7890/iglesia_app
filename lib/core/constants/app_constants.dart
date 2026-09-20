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
  static const String churchAddress = 'Dirección de la Iglesia';
  static const String welcomeMessage = 'Bienvenidos a nuestra iglesia';
  static const String churchPhone = 'Teléfono de la Iglesia';
  static const String churchEmail = 'Email de la Iglesia';
  static const String welcomeMessageSlogan = 'Bienvenidos a nuestra iglesia, donde todos son bienvenidos.';


  // --- Firestore ---
  static const String liveCollection = 'live';
  static const String liveDocId = 'current'; // documento unico con el estado actual del live

  // --- Notificaciones ---
  static const String fcmTopicLive = 'live_notifications';

  /// Canal de Android de importancia alta, para que las notificaciones
  /// aparezcan como "heads-up" (arriba de la pantalla) igual que en
  /// WhatsApp/YouTube. Debe coincidir exactamente con el `channelId`
  /// que usan las Cloud Functions al enviar
  /// (`functions/src/liveNotify.ts`, `functions/src/sendNotification.ts`).
  static const String fcmAndroidChannelId = 'high_importance_channel';
  static const String fcmAndroidChannelName = 'Notificaciones importantes';
  static const String fcmAndroidChannelDescription =
      'Avisos del Live y notificaciones generales de la iglesia';

  // --- Preferencias locales ---
  static const String themeModePrefsKey = 'theme_mode';
  static const String logoUrl = "assets/images/logo.png";
}
