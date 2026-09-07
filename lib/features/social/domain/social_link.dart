import 'package:flutter/material.dart';

/// Un enlace a una red social oficial de la iglesia.
///
/// Es intencionalmente un modelo simple (sin Firestore, sin backend):
/// las redes sociales son practicamente fijas, no hace falta
/// sobre-ingenieria aqui.
class SocialLink {
  const SocialLink({
    required this.name,
    required this.url,
    required this.icon,
  });

  final String name;
  final String url;
  final IconData icon;
}
