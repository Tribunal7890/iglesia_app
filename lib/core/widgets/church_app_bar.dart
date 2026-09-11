import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/church/application/church_settings_providers.dart';
import '../constants/app_constants.dart';
import 'church_logo_avatar.dart';

/// AppBar consistente para toda la app: logo (avatar circular) + nombre
/// de la iglesia. Se usa una sola vez, en `MainScreen`, para que todas
/// las pantallas del menu inferior compartan exactamente la misma
/// instancia visual en vez de repetir el widget en cada pantalla.
///
/// Lee nombre y logo desde `settings/church` en Firestore
/// (`churchSettingsProvider`). Mientras carga o si el documento todavia
/// no existe, usa `AppConstants.churchName` y el icono de respaldo como
/// reserva -- nunca queda en blanco.
class ChurchAppBar extends ConsumerWidget implements PreferredSizeWidget {
  const ChurchAppBar({super.key, this.actions});

  final List<Widget>? actions;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final settings = ref.watch(churchSettingsProvider).valueOrNull;

    final name = settings?.churchName.isNotEmpty == true
        ? settings!.churchName
        : AppConstants.churchName;
    final logoUrl = settings?.logoUrl ?? '';

    return AppBar(
      titleSpacing: 12,
      title: Row(
        children: [
          ChurchLogoAvatar(logoUrl: logoUrl, radius: 18),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              name,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleMedium,
            ),
          ),
        ],
      ),
      actions: actions,
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
