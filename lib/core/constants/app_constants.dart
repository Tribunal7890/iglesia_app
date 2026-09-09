/// Constantes globales de la aplicacion.
///
/// Mantener este archivo simple: solo valores que se reutilizan
/// en varias features. Evitar convertirlo en un "cajon de sastre".
class AppConstants {
  AppConstants._();

  // --- Info de la iglesia (placeholder, ajustar con datos reales) ---
  static const String churchName = 'Hospital Sobrenatural';
  static const String churchSlogan = 'Iglesia Cristiana';
  static const String churchDescription =
      'Bienvenido a la aplicacion oficial de la iglesia.';
  static const String welcomeMessage = 'Bienvenidos a nuestra iglesia';

  /// No existe todavia un archivo de logo real en el proyecto. Cuando lo
  /// agregues (por ejemplo `assets/images/logo.png`), completa esta ruta,
  /// descomenta la entrada en `pubspec.yaml` (seccion `flutter: assets:`)
  /// y actualiza `ChurchAppBar`/`SplashScreen` para usar `AssetImage` en
  /// vez del icono de respaldo. Ver README, seccion "Logo de la iglesia".
  static const String churchLogoAsset = 'assets/images/logo.jpeg';

  // --- Firestore ---
  static const String liveCollection = 'live';
  static const String liveDocId =
      'current'; // documento unico con el estado actual del live

  // --- Redes sociales ---
  // Prioridad visual en Home: WhatsApp, YouTube, Facebook.
  // Las que queden con URL vacia se muestran como "proximamente" en vez
  // de generar un link roto.
  static const String whatsappUrl = ''; // ej: https://wa.me/59170000000
  static const String youtubeChannelUrl = 'https://youtube.com/';
  static const String facebookUrl = 'https://facebook.com/';
  static const String instagramUrl = 'https://instagram.com/';
  static const String tiktokUrl = 'https://tiktok.com/';
  static const String telegramUrl = ''; // ej: https://t.me/tu_canal
  static const String websiteUrl = '';

  // --- Notificaciones ---
  static const String fcmTopicLive = 'live_notifications';

  // --- Preferencias locales ---
  static const String themeModePrefsKey = 'theme_mode';
}
