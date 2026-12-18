import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/theme_mode_provider.dart';

/// Contenido de la pestaña "Configuracion".
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final isDark = themeMode == ThemeMode.dark;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          const _SectionHeader('Información'),
          ListTile(
            leading: const Icon(Icons.lock_outline),
            title: const Text('Privacidad'),
            subtitle: const Text('Política de privacidad'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push(AppRoutes.privacy),
          ),
          const _SectionHeader('Apariencia'),
          SwitchListTile(
            title: const Text('Modo oscuro'),
            secondary: const Icon(Icons.dark_mode_outlined),
            value: isDark,
            onChanged: (enabled) {
              ref.read(themeModeProvider.notifier).toggleDark(enabled);
            },
          ),
          const _SectionHeader('Administración'),
          ListTile(
            leading: const Icon(Icons.admin_panel_settings_outlined),
            title: const Text('Administración'),
            subtitle: const Text('Acceso solo para administradores'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push(AppRoutes.adminLogin),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Text(
        title,
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.bold,
            ),
      ),
    );
  }
}
