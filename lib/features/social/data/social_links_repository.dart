import 'package:cloud_firestore/cloud_firestore.dart';

import '../domain/social_link.dart';
import '../domain/social_network_key.dart';

/// Unico punto de contacto con la coleccion `social` en Firestore.
///
/// Cada documento es una red conocida (`social/{id}`, ver
/// `SocialNetworkKey`), con campos `enabled` (bool) y `url` (string).
/// Solo lectura en esta etapa -- la pantalla para activar/desactivar y
/// cambiar URLs es la Etapa 4 (Panel administrativo).
class SocialLinksRepository {
  SocialLinksRepository(this._firestore);

  final FirebaseFirestore _firestore;

  static const _collection = 'social';

  /// Redes visibles: `enabled == true` Y con URL no vacia (regla exacta
  /// pedida). Las que no cumplan, o cuyo documento no exista todavia,
  /// simplemente no aparecen en la lista -- no se muestran atenuadas ni
  /// como "proximamente" (a diferencia de como funcionaba la version
  /// estatica anterior).
  Stream<List<SocialLink>> watchEnabledLinks() {
    return _firestore.collection(_collection).snapshots().map((snapshot) {
      final links = <SocialLink>[];

      for (final doc in snapshot.docs) {
        final key = SocialNetworkKey.fromFirestoreId(doc.id);
        if (key == null) continue; // id de red desconocido: se ignora

        final data = doc.data();
        final enabled = data['enabled'] as bool? ?? false;
        final url = (data['url'] as String?) ?? '';

        if (!enabled || url.trim().isEmpty) continue;

        links.add(SocialLink(name: key.displayName, url: url, icon: key.icon));
      }

      return links;
    });
  }
}
