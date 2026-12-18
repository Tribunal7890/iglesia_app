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
  static const String welcomeMessage = 'Bienvenidos a nuestra iglesia';

  // --- Firestore ---
  static const String liveCollection = 'live';
  static const String liveDocId = 'current'; // documento unico con el estado actual del live

  // --- Radio ---
  // URL de RESPALDO del stream. Las URLs que realmente usa la app las
  // configura el administrador en Firestore (`settings/radio`, desde el
  // panel: Administracion -> Radio); esta se usa solo si ese documento no
  // existe, no tiene URLs validas, o Firestore no responde a tiempo (ver
  // features/radio/application/radio_providers.dart).
  static const String radioStreamUrl =
      'http://uk6freenew.listen2myradio.com:3791';
  static const String radioStationName = 'Radio Jesús de Nazaret';

  /// Notificacion multimedia de la radio (audio_service). Es un canal
  /// distinto al de las notificaciones push de FCM.
  static const String radioNotificationChannelId =
      'com.example.iglesia_app.radio';
  static const String radioNotificationChannelName = 'Radio';

  /// Ícono (blanco, simple) de la notificacion multimedia. Es la misma
  /// cruz que usan las notificaciones push: `android/app/src/main/res/
  /// drawable-*/ic_stat_notify.png`. Si todavia no copiaste esos
  /// archivos a tu proyecto Android, la notificacion no se puede
  /// crear: copialos primero (ver README).
  static const String radioNotificationIcon = 'drawable/ic_stat_notify';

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
}
