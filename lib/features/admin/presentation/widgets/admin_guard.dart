import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../application/auth_providers.dart';
import '../../domain/admin_auth_state.dart';

/// Envuelve cualquier pantalla del panel administrativo y verifica
/// `adminAuthStateProvider` antes de mostrarla.
///
/// Antes de esto, solo `AdminPanelPage` (el menu) hacia esta
/// verificacion -- las 5 pantallas de abajo (Iglesia, Redes, Live,
/// Notificaciones) confiaban en que solo se llegaba a ellas navegando
/// desde ahi. Si alguien llegaba directo a la ruta (deep link,
/// navegacion programatica), veia el formulario igual, aunque no
/// pudiera guardar nada (eso ya lo bloquean las reglas de Firestore y
/// la Cloud Function del lado del servidor). Este widget cierra
/// tambien ese caso: nadie ve siquiera la pantalla sin estar
/// autorizado.
///
/// Se usa en `app_router.dart`, envolviendo cada `pageBuilder` de las
/// rutas `/admin/panel/*` -- asi ninguna pantalla nueva que se agregue
/// al panel en el futuro puede olvidarse de este chequeo.
class AdminGuard extends ConsumerWidget {
  const AdminGuard({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(adminAuthStateProvider);

    return authState.when(
      loading: () => const _LoadingScaffold(),
      error: (error, _) => Scaffold(body: Center(child: Text('Error: $error'))),
      data: (state) {
        // No se usa `ref.listen` para esto: solo dispara ante CAMBIOS
        // de estado. Si el usuario ya estaba sin autorizacion desde
        // ANTES de que esta pantalla se montara (por ejemplo, una
        // sesion que ya no es valida, llegando por un deep link), no
        // hay ningun cambio que un listener pueda detectar, y se
        // quedaria mostrando el loader para siempre. Por eso el
        // redirect se maneja aca, directamente en el build.
        if (state is! AdminAuthorized) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (context.mounted) {
              context.pushReplacement(AppRoutes.adminLogin);
            }
          });
          return const _LoadingScaffold();
        }
        return child;
      },
    );
  }
}

class _LoadingScaffold extends StatelessWidget {
  const _LoadingScaffold();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}
