/// Constantes globales de la aplicacion.
///
/// Mantener este archivo simple: solo valores que se reutilizan
/// en varias features. Evitar convertirlo en un "cajon de sastre".
class AppConstants {
  AppConstants._();

  // --- Info de la iglesia (placeholder, ajustar con datos reales) ---
  static const String churchName = 'Nombre de la Iglesia';
  static const String churchDescription =
      'Bienvenido a la aplicacion oficial de la iglesia.';

  // --- Firestore ---
  static const String liveCollection = 'live';
  static const String liveDocId = 'current'; // documento unico con el estado actual del live

  // --- Redes sociales (placeholders) ---
  static const String facebookUrl = 'https://facebook.com/';
  static const String instagramUrl = 'https://instagram.com/';
  static const String youtubeChannelUrl = 'https://youtube.com/';
  static const String tiktokUrl = 'https://tiktok.com/';

  // --- Notificaciones ---
  static const String fcmTopicLive = 'live_notifications';
}
