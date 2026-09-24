import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iglesia_app/core/widgets/church_logo_avatar.dart';
import 'package:iglesia_app/features/church/application/church_settings_providers.dart';
import 'package:flutter_svg/flutter_svg.dart';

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
    final settings = ref.watch(churchSettingsProvider).valueOrNull;
    final logoUrl = settings?.logoUrl ?? '';
    final theme = Theme.of(context);
    final name = settings?.churchName.isNotEmpty == true
        ? settings!.churchName
        : AppConstants.churchName;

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
      appBar: AppBar(
        backgroundColor: theme.colorScheme.surface,
        foregroundColor: theme.colorScheme.onSurface,
        elevation: 3,
        shadowColor: theme.colorScheme.onSurface.withOpacity(0.08),
        scrolledUnderElevation: 3,
        surfaceTintColor: Colors.transparent,
        centerTitle: true,
        titleSpacing: 12,
        // title: const Text('Administración')
        title: Row(
          children: [
            const SizedBox(width: 12),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Administración',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: theme.colorScheme.onSurface,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.3,
                    ),
                  ),
                  // Text(
                  //   ('TV Jesús de Nazaret').toUpperCase(),
                  //   style: theme.textTheme.bodySmall?.copyWith(
                  //     fontWeight: FontWeight.w800,
                  //     color: theme.colorScheme.secondary,
                  //     letterSpacing: 1.2,
                  //   ),
                  // ),
                ],
              ),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: 24,
              vertical: 32,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: 440,
              ),
              child: Container(
                padding: const EdgeInsets.fromLTRB(
                  24,
                  32,
                  24,
                  28,
                ),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(
                    color: theme.colorScheme.outlineVariant,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: theme.colorScheme.shadow.withOpacity(0.08),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 88,
                      height: 88,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: theme.colorScheme.surfaceContainerHighest,
                        border: Border.all(
                          color: theme.colorScheme.outlineVariant,
                          width: 2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: theme.colorScheme.shadow.withOpacity(0.10),
                            blurRadius: 14,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: ClipOval(
                        child: ChurchLogoAvatar(
                          logoUrl: logoUrl,
                          radius: 44,
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Acceso administrativo',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: theme.colorScheme.onSurface,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Inicia sesión con la cuenta de Google '
                      'autorizada para administrar $name.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 28),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 9,
                      ),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.secondaryContainer,
                        borderRadius: BorderRadius.circular(50),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.lock_outline,
                            size: 17,
                            color: theme.colorScheme.onSecondaryContainer,
                          ),
                          const SizedBox(width: 12),
                          Text(
                            'Acceso restringido',
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: theme.colorScheme.onSecondaryContainer,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 28),
                    authState.when(
                      loading: () => const Padding(
                        padding: EdgeInsets.all(12),
                        child: CircularProgressIndicator(),
                      ),
                      error: (error, _) => _ErrorRetry(
                        message: error.toString(),
                      ),
                      data: (state) {
                        if (state is AdminAuthorized) {
                          WidgetsBinding.instance.addPostFrameCallback((_) {
                            if (context.mounted) {
                              context.pushReplacement(
                                AppRoutes.adminPanel,
                              );
                            }
                          });

                          return const CircularProgressIndicator();
                        }

                        return const _GoogleSignInButton();
                      },
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Solo las cuentas autorizadas pueden '
                      'acceder al panel administrativo.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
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
  ConsumerState<_GoogleSignInButton> createState() =>
      _GoogleSignInButtonState();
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
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = 'No se pudo iniciar sesión. Intenta nuevamente.';
        });
      }
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    if (_loading) {
      return const Padding(
        padding: EdgeInsets.all(12),
        child: CircularProgressIndicator(),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: double.infinity,
          height: 54,
          child: OutlinedButton(
            onPressed: _signIn,
            style: OutlinedButton.styleFrom(
              backgroundColor: colorScheme.surface,
              foregroundColor: colorScheme.onSurface,
              side: BorderSide(
                color: colorScheme.outlineVariant,
                width: 1.2,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              padding: const EdgeInsets.symmetric(
                horizontal: 20,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SvgPicture.asset(
                  AppConstants.google,
                  width: 22,
                  height: 22,
                ),
                const SizedBox(width: 14),
                Text(
                  'Continuar con Google',
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: colorScheme.onSurface,
                  ),
                ),
              ],
            ),
          ),
        ),
        if (_error != null) ...[
          const SizedBox(height: 12),
          Text(
            _error!,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: colorScheme.error,
            ),
          ),
        ],
      ],
    );
  }
}

// class _GoogleSignInButtonState extends ConsumerState<_GoogleSignInButton> {
//   bool _loading = false;
//   String? _error;

//   Future<void> _signIn() async {
//     setState(() {
//       _loading = true;
//       _error = null;
//     });

//     try {
//       await ref.read(authServiceProvider).signInWithGoogle();
//       // Si vuelve null, el usuario cancelo el selector de cuentas: no
//       // es un error, simplemente no hacemos nada mas.
//     } catch (e) {
//       setState(() => _error = 'No se pudo iniciar sesión. Intenta nuevamente.');
//     } finally {
//       if (mounted) setState(() => _loading = false);
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     final theme = Theme.of(context);
//     if (_loading) return const CircularProgressIndicator();

//     return Column(
//       mainAxisSize: MainAxisSize.min,
//       children: [
//         FilledButton.icon(
//           style: FilledButton.styleFrom( backgroundColor: theme.colorScheme.secondaryFixed, foregroundColor: theme.colorScheme.onSecondaryFixed ),
//           onPressed: _signIn,
//           icon: const Icon(Icons.login),
//           label: const Text('Continuar con Google'),
//         ),
//         if (_error != null) ...[
//           const SizedBox(height: 12),
//           Text(
//             _error!,
//             style: TextStyle(color: theme.colorScheme.error),
//             textAlign: TextAlign.center,
//           ),
//         ],
//       ],
//     );
//   }
// }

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
