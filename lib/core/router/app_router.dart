import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/admin/presentation/admin_church_settings_page.dart';
import '../../features/admin/presentation/admin_live_settings_page.dart';
import '../../features/admin/presentation/admin_login_page.dart';
import '../../features/admin/presentation/admin_notification_page.dart';
import '../../features/admin/presentation/admin_panel_page.dart';
import '../../features/admin/presentation/admin_radio_settings_page.dart';
import '../../features/admin/presentation/admin_social_links_page.dart';
import '../../features/admin/presentation/widgets/admin_guard.dart';
import '../../features/main/presentation/main_screen.dart';
import '../../features/privacy/presentation/privacy_policy_screen.dart';
import '../../features/splash/presentation/splash_screen.dart';
import 'app_routes.dart';

/// Provider del router. Usar un provider (en vez de un GoRouter global
/// estatico) permite mas adelante reaccionar a estado externo si hiciera
/// falta (por ejemplo, redirecciones), sin reescribir esta clase.
final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: AppRoutes.splash,
    debugLogDiagnostics: false,
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        name: 'splash',
        pageBuilder: (context, state) => _buildPage(state, const SplashScreen()),
      ),
      GoRoute(
        path: AppRoutes.home,
        name: 'home',
        pageBuilder: (context, state) => _buildPage(state, const MainScreen()),
      ),
      // Se abre desde Configuracion -> Privacidad (ya no es una pestaña).
      GoRoute(
        path: AppRoutes.privacy,
        name: 'privacy',
        pageBuilder: (context, state) =>
            _buildPage(state, const PrivacyPolicyScreen()),
      ),
      GoRoute(
        path: AppRoutes.adminLogin,
        name: 'adminLogin',
        pageBuilder: (context, state) => _buildPage(state, const AdminLoginPage()),
      ),
      // Las 5 rutas del panel administrativo van envueltas en
      // AdminGuard: ninguna se muestra sin verificar autorizacion
      // primero, sin importar como se llegue a la ruta (ver Etapa 8).
      GoRoute(
        path: AppRoutes.adminPanel,
        name: 'adminPanel',
        pageBuilder: (context, state) =>
            _buildPage(state, const AdminGuard(child: AdminPanelPage())),
      ),
      GoRoute(
        path: AppRoutes.adminChurchSettings,
        name: 'adminChurchSettings',
        pageBuilder: (context, state) => _buildPage(
          state,
          const AdminGuard(child: AdminChurchSettingsPage()),
        ),
      ),
      GoRoute(
        path: AppRoutes.adminSocialLinks,
        name: 'adminSocialLinks',
        pageBuilder: (context, state) => _buildPage(
          state,
          const AdminGuard(child: AdminSocialLinksPage()),
        ),
      ),
      GoRoute(
        path: AppRoutes.adminRadioSettings,
        name: 'adminRadioSettings',
        pageBuilder: (context, state) => _buildPage(
          state,
          const AdminGuard(child: AdminRadioSettingsPage()),
        ),
      ),
      GoRoute(
        path: AppRoutes.adminLiveSettings,
        name: 'adminLiveSettings',
        pageBuilder: (context, state) => _buildPage(
          state,
          const AdminGuard(child: AdminLiveSettingsPage()),
        ),
      ),
      GoRoute(
        path: AppRoutes.adminNotifications,
        name: 'adminNotifications',
        pageBuilder: (context, state) => _buildPage(
          state,
          const AdminGuard(child: AdminNotificationPage()),
        ),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Text('Pagina no encontrada: ${state.uri}'),
      ),
    ),
  );
});

/// Transicion de pagina simple (fade), liviana para dispositivos de
/// gama baja. Evitamos transiciones custom mas costosas (parallax,
/// shared element, etc.) que no aportan valor a este proyecto.
CustomTransitionPage _buildPage(GoRouterState state, Widget child) {
  return CustomTransitionPage(
    key: state.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 180),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      return FadeTransition(opacity: animation, child: child);
    },
  );
}
