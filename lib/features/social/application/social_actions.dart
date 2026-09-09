import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../domain/social_link.dart';

/// Abre el enlace de una red social externamente.
///
/// Compartido entre el Home (fila prioritaria) y la pantalla de Redes
/// (listado completo) para no duplicar esta logica en dos lugares.
/// Si la red todavia no tiene URL configurada (`AppConstants`), muestra
/// un aviso de "proximamente" en vez de intentar abrir un link vacio.
Future<void> openSocialLink(BuildContext context, SocialLink link) async {
  if (!link.isConfigured) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${link.name} estara disponible proximamente')),
    );
    return;
  }

  final uri = Uri.tryParse(link.url);
  if (uri == null) return;

  final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
  if (!opened && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('No se pudo abrir ${link.name}')),
    );
  }
}
