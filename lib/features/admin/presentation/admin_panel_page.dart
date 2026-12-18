import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../application/auth_providers.dart';
import '../domain/admin_auth_state.dart';
import '../domain/admin_user.dart';

/// Pantalla `AdminPanelPage`: menú de secciones del panel administrativo
/// (Iglesia, Redes sociales, YouTube Live y Notificaciones -- las 4 ya
/// son funcionales, Etapas 4-7).
///
/// Ya no verifica autorización por su cuenta: `AdminGuard` (envuelto en
/// `app_router.dart` alrededor de esta y de las otras 4 pantallas del
/// panel) lo hace de forma centralizada, para no repetir esa lógica en
/// cada pantalla (ver Etapa 8, seguridad).
class AdminPanelPage extends ConsumerWidget {
  const AdminPanelPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // AdminGuard ya garantizo que solo llegamos aca con el estado
    // AdminAuthorized -- este watch es solo para tomar los datos del
    // admin (nombre/foto) para el encabezado, no para verificar acceso.
    final state = ref.watch(adminAuthStateProvider).valueOrNull;
    final admin = state is AdminAuthorized ? state.admin : null;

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
        child: admin == null
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.symmetric(vertical: 8),
                children: [
                  _AdminHeader(admin: admin),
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
                    leading: const Icon(Icons.radio_outlined),
                    title: const Text('Radio'),
                    subtitle: const Text('URLs del streaming y servidores alternativos'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.push(AppRoutes.adminRadioSettings),
                  ),
                  ListTile(
                    leading: const Icon(Icons.live_tv_outlined),
                    title: const Text('YouTube Live'),
                    subtitle: const Text('Configurar y activar transmisiones'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.push(AppRoutes.adminLiveSettings),
                  ),
                  ListTile(
                    leading: const Icon(Icons.notifications_outlined),
                    title: const Text('Notificaciones'),
                    subtitle: const Text('Enviar notificaciones manuales'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.push(AppRoutes.adminNotifications),
                  ),
                ],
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
