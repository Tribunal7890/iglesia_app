import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iglesia_app/core/theme/app_theme.dart';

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
      shape: const Border(
        bottom: BorderSide(
          color: AppColors.borderLight,
          width: 1,
        ),
      ),
      title: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: theme.colorScheme.surface,
              boxShadow: [
                BoxShadow(
                  color: AppColors.fireGold.withOpacity(0.30),
                  blurRadius: 1,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: ChurchLogoAvatar(logoUrl: logoUrl, radius: 18),
          ),
          const SizedBox(width: 12),
          // const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppConstants.churchSlogan.toUpperCase(),
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: theme.colorScheme.secondary,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.2,
                    ),
              ),
              Text(
                name,
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.primary,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
        ],
      ),
      actions: actions,
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
