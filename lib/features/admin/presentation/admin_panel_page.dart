import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../application/auth_providers.dart';
import '../domain/admin_auth_state.dart';
import '../domain/admin_user.dart';

/// Pantalla `AdminPanelPage`: menú de secciones del panel administrativo.
///
/// Iglesia, Redes sociales y YouTube Live ya son funcionales (Etapas
/// 4-5). Notificaciones queda "Próximamente" -- son las Etapas 6-7 de
/// tu plan, todavía no implementadas.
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

            return ListView(
              padding: const EdgeInsets.symmetric(vertical: 8),
              children: [
                _AdminHeader(admin: state.admin),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.church_outlined),
                  title: const Text('Iglesia'),
                  subtitle: const Text('Nombre, descripción, logo, contacto'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push(AppRoutes.adminChurchSettings),
                ),
                ListTile(
                  leading: const Icon(Icons.share_outlined),
                  title: const Text('Redes sociales'),
                  subtitle: const Text('Activar/desactivar y editar URLs'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push(AppRoutes.adminSocialLinks),
                ),
                ListTile(
                  leading: const Icon(Icons.live_tv_outlined),
                  title: const Text('YouTube Live'),
                  subtitle: const Text('Configurar y activar transmisiones'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push(AppRoutes.adminLiveSettings),
                ),
                const _ComingSoonTile(
                  icon: Icons.notifications_outlined,
                  title: 'Notificaciones',
                  subtitle: 'Enviar notificaciones manuales',
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _AdminHeader extends StatelessWidget {
  const _AdminHeader({required this.admin});

  final AdminUser admin;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          CircleAvatar(
            radius: 24,
            backgroundImage:
                admin.photoUrl.isNotEmpty ? NetworkImage(admin.photoUrl) : null,
            child: admin.photoUrl.isEmpty ? const Icon(Icons.person) : null,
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
                Text(admin.email, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ComingSoonTile extends StatelessWidget {
  const _ComingSoonTile({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ListTile(
      leading: Icon(icon, color: theme.colorScheme.outline),
      title: Text(title, style: TextStyle(color: theme.colorScheme.outline)),
      subtitle: Text(subtitle, style: TextStyle(color: theme.colorScheme.outline)),
      trailing: Text(
        'Próximamente',
        style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.outline),
      ),
      enabled: false,
    );
  }
}
