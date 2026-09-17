import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/router/app_routes.dart';
import '../application/auth_providers.dart';
import '../domain/admin_auth_state.dart';

/// Pantalla `AdminLoginPage`.
///
/// Flujo: boton "Continuar con Google" -> Google Sign-In -> Firebase
/// Auth -> se resuelve `adminAuthStateProvider` (consulta `admins/{uid}`)
/// -> si esta autorizado, navega sola al panel; si no, muestra el
/// mensaje de acceso denegado y cierra sesion automaticamente.
class AdminLoginPage extends ConsumerWidget {
  const AdminLoginPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(adminAuthStateProvider);

    // Reacciona cuando la cuenta NO esta autorizada (avisa y cierra
    // sesion). El caso AdminAuthorized se maneja directamente en el
    // build de abajo, no aca -- ver el comentario en el data: branch
    // sobre por que ref.listen no alcanza para ese caso.
    ref.listen(adminAuthStateProvider, (previous, next) {
      next.whenData((state) async {
        if (state is AdminUnauthorized) {
          await ref.read(authServiceProvider).signOut();
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                  'No tienes permisos para acceder al panel administrativo.',
                ),
              ),
            );
          }
        }
      });
    });

    return Scaffold(
      appBar: AppBar(title: const Text('Administración')),
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircleAvatar(
                  radius: 40,
                  backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                  child: Icon(
                    Icons.church,
                    size: 40,
                    color: Theme.of(context).colorScheme.onPrimaryContainer,
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'Administración',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 8),
                Text(
                  'Inicia sesión con la cuenta de Google autorizada para '
                  'administrar ${AppConstants.churchName}.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 32),
                authState.when(
                  loading: () => const CircularProgressIndicator(),
                  error: (error, _) => _ErrorRetry(message: error.toString()),
                  data: (state) {
                    // `ref.listen` (arriba) solo dispara ante CAMBIOS de
                    // estado -- si ya estabas autorizado desde ANTES de
                    // entrar a esta pantalla (volviendo a "Administración"
                    // con la sesion todavia activa), no hay ningun cambio
                    // que detectar y el listener nunca se ejecuta. Por
                    // eso este caso se maneja aca directamente, en el
                    // propio build, en vez de depender solo del listener.
                    if (state is AdminAuthorized) {
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        if (context.mounted) {
                          context.pushReplacement(AppRoutes.adminPanel);
                        }
                      });
                      return const CircularProgressIndicator();
                    }
                    return const _GoogleSignInButton();
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _GoogleSignInButton extends ConsumerStatefulWidget {
  const _GoogleSignInButton();

  @override
  ConsumerState<_GoogleSignInButton> createState() => _GoogleSignInButtonState();
}

class _GoogleSignInButtonState extends ConsumerState<_GoogleSignInButton> {
  bool _loading = false;
  String? _error;

  Future<void> _signIn() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      await ref.read(authServiceProvider).signInWithGoogle();
      // Si vuelve null, el usuario cancelo el selector de cuentas: no
      // es un error, simplemente no hacemos nada mas.
    } catch (e) {
      setState(() => _error = 'No se pudo iniciar sesión. Intenta nuevamente.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const CircularProgressIndicator();

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        FilledButton.icon(
          onPressed: _signIn,
          icon: const Icon(Icons.login),
          label: const Text('Continuar con Google'),
        ),
        if (_error != null) ...[
          const SizedBox(height: 12),
          Text(
            _error!,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
            textAlign: TextAlign.center,
          ),
        ],
      ],
    );
  }
}

class _ErrorRetry extends StatelessWidget {
  const _ErrorRetry({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.error_outline, color: Theme.of(context).colorScheme.error),
        const SizedBox(height: 8),
        Text(
          'Ocurrió un problema al verificar la sesión.\n$message',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}
