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
  static const String churchName = 'Hospital Sobrenatural';
  static const String churchSlogan = 'Iglesia Cristiana';
  static const String churchAddress = 'Dirección de la Iglesia';
  static const String welcomeMessage = 'Bienvenidos a TV Jesús de Nazaret';
  static const String churchPhone = 'Teléfono de la Iglesia';
  static const String churchEmail = 'Email de la Iglesia';
  static const String welcomeMessageSlogan = 'Somos una señal de radio y televisión, comprometida con llevar el verbo de Dios a todos los rincones de internet, síguenos en nuestra misión de evangelización y culto de fé, acompáñanos en nuestras oraciones en vivo, ¡amén hermanos y hermanas sean bienvenidos y bienvenidas!';
  static const String welcomeMessageSplash = '“Porque donde están dos o tres congregados en mi nombre, allí estoy yo en medio de ellos.”';
  static const String subtitleMessageSplash = '— MATEO 18:20 —';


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
  static const String logoUrl = "assets/icon/icon.png";
  static const String google = "assets/icons/google.svg";
  static const String whatsapp = "assets/icons/whatsapp.svg";
  static const String instagram = "assets/icons/instagram.svg";
  static const String telegram = "assets/icons/telegram.svg";
  static const String tiktok = "assets/icons/tiktok.svg";
  static const String facebook = "assets/icons/facebook.svg";
  static const String youtube = "assets/icons/youtube.svg";
}
