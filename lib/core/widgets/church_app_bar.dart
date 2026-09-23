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
      backgroundColor: theme.colorScheme.surface,
      foregroundColor: theme.colorScheme.onSurface,
      elevation: 3,
      shadowColor: theme.colorScheme.onSurface.withOpacity(0.08),
      scrolledUnderElevation: 3,
      surfaceTintColor: Colors.transparent,
      centerTitle: true,
      titleSpacing: 12,
      title: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: theme.colorScheme.onPrimary,
              boxShadow: [
                BoxShadow(
                  color: theme.colorScheme.onSurface.withOpacity(0.08),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
              // border: Border.all(
              //     color: theme.colorScheme.secondary.withOpacity(0.8),
              //     width: 3),
            ),
            child: ClipOval(
              child: ChurchLogoAvatar(logoUrl: logoUrl, radius: 18),
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.onSurface,
                    letterSpacing: 0.3,
                  ),
                ),
                Text(
                  AppConstants.churchSlogan.toUpperCase(),
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: theme.colorScheme.secondary,
                    letterSpacing: 1.2,
                  ),
                ),
              ],
            ),
            // child: Text(
            //   name,
            //     overflow: TextOverflow.ellipsis,
            //     style: theme.textTheme.titleMedium,
            //   ),
          ),
        ],
      ),
      actions: actions,
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
