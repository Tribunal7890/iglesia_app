import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../application/auth_providers.dart';
import '../domain/admin_auth_state.dart';

/// Pantalla `AdminPanelPage`.
///
/// PLACEHOLDER para esta etapa: solo confirma que el login + la
/// autorización funcionan (muestra los datos del admin autenticado y el
/// botón de cerrar sesión). Las secciones reales (Iglesia, Redes,
/// YouTube Live, Notificaciones) se agregan en la Etapa 4.
///
/// También sirve como guarda de seguridad: si alguien llega a esta
/// ruta sin estar autorizado (por ejemplo, reabre la app con una sesión
/// vieja que dejó de ser admin), se lo redirige solo de vuelta al
/// login.
class AdminPanelPage extends ConsumerWidget {
  const AdminPanelPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(adminAuthStateProvider);

    ref.listen(adminAuthStateProvider, (previous, next) {
      next.whenData((state) {
        if (state is! AdminAuthorized) {
          context.go(AppRoutes.adminLogin);
        }
      });
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('Panel administrativo'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Cerrar sesión',
            onPressed: () => ref.read(authServiceProvider).signOut(),
          ),
        ],
      ),
      body: SafeArea(
        child: authState.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => Center(child: Text('Error: $error')),
          data: (state) {
            if (state is! AdminAuthorized) {
              // El listener de arriba ya esta redirigiendo; esto es
              // solo para no mostrar nada raro en el frame intermedio.
              return const Center(child: CircularProgressIndicator());
            }

            final admin = state.admin;

            return Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 24,
                        backgroundImage: admin.photoUrl.isNotEmpty
                            ? NetworkImage(admin.photoUrl)
                            : null,
                        child: admin.photoUrl.isEmpty
                            ? const Icon(Icons.person)
                            : null,
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              admin.name.isNotEmpty ? admin.name : admin.email,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            Text(
                              admin.email,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Sesión iniciada correctamente como administrador.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Las secciones de Iglesia, Redes, YouTube Live y '
                    'Notificaciones se agregan en la próxima etapa.',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.outline,
                        ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
