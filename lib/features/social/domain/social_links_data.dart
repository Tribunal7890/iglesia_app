import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import 'social_link.dart';

/// Fuente unica de la lista de redes sociales. Ni el Home ni la pantalla
/// de Redes repiten esta lista por su cuenta: ambas leen de aca, asi que
/// agregar/quitar una red o cambiar su URL se hace en un solo lugar
/// (`AppConstants`) y se refleja en toda la app automaticamente.
class SocialLinksData {
  SocialLinksData._();

  // static const List<SocialLink> all = [
  //   SocialLink(
  //     name: 'WhatsApp',
  //     url: AppConstants.whatsappUrl,
  //     icon: Icons.chat_outlined,
  //   ),
  //   SocialLink(
  //     name: 'YouTube',
  //     url: AppConstants.youtubeChannelUrl,
  //     icon: Icons.play_circle_outline,
  //   ),
  //   SocialLink(
  //     name: 'Facebook',
  //     url: AppConstants.facebookUrl,
  //     icon: Icons.facebook,
  //   ),
  //   SocialLink(
  //     name: 'Instagram',
  //     url: AppConstants.instagramUrl,
  //     icon: Icons.camera_alt_outlined,
  //   ),
  //   SocialLink(
  //     name: 'TikTok',
  //     url: AppConstants.tiktokUrl,
  //     icon: Icons.music_note_outlined,
  //   ),
  //   SocialLink(
  //     name: 'Telegram',
  //     url: AppConstants.telegramUrl,
  //     icon: Icons.send_outlined,
  //   ),
  //   SocialLink(
  //     name: 'Pagina web',
  //     url: AppConstants.websiteUrl,
  //     icon: Icons.language_outlined,
  //   ),
  // ];

  // static const List<String> _priorityNames = ['WhatsApp', 'YouTube', 'Facebook'];

  // /// Las 3 redes que se destacan en el Home (WhatsApp, YouTube, Facebook).
  // static List<SocialLink> get priority =>
  //     all.where((link) => _priorityNames.contains(link.name)).toList();
}
