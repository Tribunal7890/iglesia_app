import 'package:cloud_firestore/cloud_firestore.dart';

import '../domain/social_link.dart';
import '../domain/social_network_key.dart';

/// Unico punto de contacto con la coleccion `social` en Firestore.
///
/// Cada documento es una red conocida (`social/{id}`, ver
/// `SocialNetworkKey`), con campos `enabled` (bool) y `url` (string).
class SocialLinksRepository {
  SocialLinksRepository(this._firestore);

  final FirebaseFirestore _firestore;

  static const _collection = 'social';

  /// Redes visibles para la app publica: `enabled == true` Y con URL no
  /// vacia. Las que no cumplan, o cuyo documento no exista todavia,
  /// simplemente no aparecen en la lista -- no se muestran atenuadas ni
  /// como "proximamente".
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

  /// Para el panel administrativo (Etapa 4): TODAS las redes del
  /// catalogo, esten o no configuradas todavia, para poder mostrar el
  /// formulario completo de edicion (a diferencia de `watchEnabledLinks`,
  /// que solo devuelve las que ya estan listas para la app publica).
  Stream<Map<SocialNetworkKey, ({bool enabled, String url})>> watchAllForAdmin() {
    return _firestore.collection(_collection).snapshots().map((snapshot) {
      final dataByNetworkId = <String, Map<String, dynamic>>{
        for (final doc in snapshot.docs) doc.id: doc.data(),
      };

      return {
        for (final key in SocialNetworkKey.values)
          key: (
            enabled: (dataByNetworkId[key.firestoreId]?['enabled'] as bool?) ?? false,
            url: (dataByNetworkId[key.firestoreId]?['url'] as String?) ?? '',
          ),
      };
    });
  }

  /// Guarda `enabled` y `url` para una sola red. Solo la llama la
  /// pantalla de administracion. La regla de Firestore (`isAdmin()`) es
  /// la que realmente protege esto -- este metodo no verifica permisos.
  Future<void> saveNetwork(
    SocialNetworkKey key, {
    required bool enabled,
    required String url,
  }) {
    return _firestore.collection(_collection).doc(key.firestoreId).set({
      'enabled': enabled,
      'url': url,
    }, SetOptions(merge: true));
  }
}
