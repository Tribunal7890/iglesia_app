import 'package:cloud_firestore/cloud_firestore.dart';

import '../domain/church_settings.dart';

/// Unico punto de contacto con `settings/church` en Firestore.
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

  /// Solo la llama la pantalla de administracion (Etapa 4). La regla de
  /// Firestore (`isAdmin()`) es la que realmente protege esto -- este
  /// metodo no hace ninguna verificacion de permisos por su cuenta.
  Future<void> saveChurchSettings(ChurchSettings settings, String updatedByUid) {
    return _doc.set({
      ...settings.toMap(),
      'updatedAt': FieldValue.serverTimestamp(),
      'updatedBy': updatedByUid,
    }, SetOptions(merge: true));
  }
}
