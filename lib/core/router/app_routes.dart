/// Nombres y paths de las rutas de la app, centralizados para no repetir
/// strings sueltos.
///
/// Solo hay 2 rutas de verdad: splash y home. Redes, Privacidad y
/// Configuracion ya no son rutas separadas: son pestañas dentro de
/// `MainScreen` (ver `features/main/presentation/main_screen.dart`),
/// controladas por estado local, no por GoRouter.
class AppRoutes {
  AppRoutes._();

  static const String splash = '/';
  static const String home = '/home';
}
