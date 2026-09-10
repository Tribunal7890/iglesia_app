import 'package:flutter/material.dart';

import '../constants/app_constants.dart';

/// AppBar consistente para toda la app: logo (avatar circular) + nombre
/// de la iglesia. Se usa una sola vez, en `MainScreen`, para que todas
/// las pantallas del menu inferior compartan exactamente la misma
/// instancia visual en vez de repetir el widget en cada pantalla.
///
/// No hay todavia un archivo de logo real en el proyecto (ver
/// `AppConstants.churchLogoAsset` y el README), asi que se usa un icono
/// de respaldo. Cuando agregues el logo real:
/// 1. Coloca el archivo en `assets/images/logo.png`.
/// 2. Descomenta la seccion `assets:` en `pubspec.yaml`.
/// 3. Reemplaza el `child: Icon(...)` de abajo por:
///    `backgroundImage: const AssetImage(AppConstants.churchLogoAsset)`.
class ChurchAppBar extends StatelessWidget implements PreferredSizeWidget {
  const ChurchAppBar({super.key, this.actions});

  final List<Widget>? actions;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AppBar(
      titleSpacing: 12,
      title: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: theme.colorScheme.primaryContainer,
            child: Icon(
              Icons.church,
              size: 20,
              color: theme.colorScheme.onPrimaryContainer,
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              AppConstants.churchName,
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
