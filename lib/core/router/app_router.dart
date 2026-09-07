import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/home/presentation/home_screen.dart';
import '../../features/live/presentation/live_screen.dart';
import '../../features/social/presentation/social_screen.dart';
import 'app_routes.dart';

/// Provider del router. Usar un provider (en vez de un GoRouter global
/// estatico) permite mas adelante reaccionar a estado externo si hiciera
/// falta (por ejemplo, redirecciones), sin reescribir esta clase.
final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: AppRoutes.home,
    debugLogDiagnostics: false,
    routes: [
      GoRoute(
        path: AppRoutes.home,
        name: 'home',
        pageBuilder: (context, state) => _buildPage(state, const HomeScreen()),
      ),
      GoRoute(
        path: AppRoutes.live,
        name: 'live',
        pageBuilder: (context, state) => _buildPage(state, const LiveScreen()),
      ),
      GoRoute(
        path: AppRoutes.social,
        name: 'social',
        pageBuilder: (context, state) => _buildPage(state, const SocialScreen()),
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
