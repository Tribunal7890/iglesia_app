/// Nombres y paths de las rutas de la app, centralizados para no repetir
/// strings sueltos.
///
/// Splash y Home son las rutas del area publica. Redes, Privacidad y
/// Configuracion NO son rutas separadas: son pestañas dentro de
/// `MainScreen` (ver `features/main/presentation/main_screen.dart`),
/// controladas por estado local, no por GoRouter.
///
/// `adminLogin` y `adminPanel` son el area administrativa (Etapa 1),
/// fuera del `MainScreen`/bottom nav: se llega a ellas desde el boton
/// "Administración" en Configuración.
class AppRoutes {
  AppRoutes._();

  static const String splash = '/';
  static const String home = '/home';
  static const String privacy = '/privacy';
  static const String adminLogin = '/admin';
  static const String adminPanel = '/admin/panel';
  static const String adminChurchSettings = '/admin/panel/iglesia';
  static const String adminSocialLinks = '/admin/panel/redes';
  static const String adminLiveSettings = '/admin/panel/live';
  static const String adminRadioSettings = '/admin/panel/radio';
  static const String adminNotifications = '/admin/panel/notificaciones';
}
