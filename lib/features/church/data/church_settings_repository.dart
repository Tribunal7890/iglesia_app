import 'package:cloud_firestore/cloud_firestore.dart';

import '../domain/church_settings.dart';

/// Unico punto de contacto con `settings/church` en Firestore.
///
/// Solo lectura en esta etapa: el metodo para guardar cambios se agrega
/// en la Etapa 4 (Panel administrativo), junto con la pantalla que lo
/// usa -- no antes, para no dejar codigo sin usar todavia.
class ChurchSettingsRepository {
  ChurchSettingsRepository(this._firestore);

  final FirebaseFirestore _firestore;

  static const _collection = 'settings';
  static const _docId = 'church';

  DocumentReference<Map<String, dynamic>> get _doc =>
      _firestore.collection(_collection).doc(_docId);

  /// Stream en tiempo real. Emite `null` si el documento no existe
  /// todavia (antes de la primera configuracion del administrador).
  Stream<ChurchSettings?> watchChurchSettings() {
    return _doc.snapshots().map(ChurchSettings.fromSnapshot);
  }
}
