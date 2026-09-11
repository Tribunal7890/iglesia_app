import 'package:flutter/material.dart';

/// Redes sociales que la app sabe mostrar.
///
/// `firestoreId` es el id del documento en la coleccion `social` de
/// Firestore (`social/{firestoreId}`, con campos `enabled` y `url`).
/// El nombre y el icono son fijos en la app (no tiene sentido
/// administrarlos desde Firestore); lo unico dinamico por red es si
/// esta activada y su URL -- eso vive en `SocialLinksRepository`.
///
/// Nota: solo se incluyen las 6 redes de la estructura de Firestore
/// pedida (facebook, instagram, tiktok, youtube, whatsapp, website).
/// Telegram, que existia en la version anterior (estatica) de esta
/// pantalla, no forma parte de esa estructura y se quito de la lista
/// dinamica.
enum SocialNetworkKey {
  whatsapp('whatsapp', 'WhatsApp', Icons.chat_outlined),
  youtube('youtube', 'YouTube', Icons.play_circle_outline),
  facebook('facebook', 'Facebook', Icons.facebook),
  instagram('instagram', 'Instagram', Icons.camera_alt_outlined),
  tiktok('tiktok', 'TikTok', Icons.music_note_outlined),
  website('website', 'Página web', Icons.language_outlined);

  const SocialNetworkKey(this.firestoreId, this.displayName, this.icon);

  final String firestoreId;
  final String displayName;
  final IconData icon;

  static SocialNetworkKey? fromFirestoreId(String id) {
    for (final key in values) {
      if (key.firestoreId == id) return key;
    }
    return null;
  }
}
