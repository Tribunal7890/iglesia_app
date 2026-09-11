import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../domain/social_link.dart';

/// Abre el enlace de una red social externamente.
///
/// Compartido entre el Home (fila prioritaria) y la pantalla de Redes
/// (listado completo) para no duplicar esta logica en dos lugares.
/// La guarda de `isConfigured` es una salvaguarda defensiva (por si la
/// lista cambia justo entre que se pinta y se toca la tarjeta) -- en
/// condiciones normales, `socialLinksProvider` ya filtra las redes sin
/// URL antes de que lleguen aca.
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
