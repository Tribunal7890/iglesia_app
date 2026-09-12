import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:iglesia_app/core/constants/app_constants.dart';

/// Avatar circular con el logo de la iglesia.
///
/// Si `logoUrl` viene de Firestore (`settings/church.logoUrl`, via
/// `churchSettingsProvider`) y no esta vacio, muestra esa imagen real
/// (cacheada con `cached_network_image`, ya usado en el proyecto para
/// los thumbnails). Si esta vacio o todavia no cargo, muestra el icono
/// de respaldo -- ya no hace falta un asset local empaquetado en la app,
/// el logo se administra desde el panel (Etapa 4).
class ChurchLogoAvatar extends StatelessWidget {
  const ChurchLogoAvatar(
      {super.key, required this.logoUrl, required this.radius});

  final String logoUrl;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (logoUrl.isEmpty) {
      return CircleAvatar(
        radius: radius,
        backgroundColor: theme.colorScheme.primaryContainer,
        // child: Icon(
        //   Icons.church,
        //   size: radius,
        //   color: theme.colorScheme.onPrimaryContainer,
        // ),
        child: ClipOval(
          child: Image.asset(
            AppConstants.logoUrl,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) =>
                Icon(Icons.church, color: theme.colorScheme.onPrimaryContainer),
          ),
        ),
      );
    }

    return CircleAvatar(
      radius: radius,
      backgroundColor: theme.colorScheme.primaryContainer,
      backgroundImage: CachedNetworkImageProvider(logoUrl),
    );
  }
}
