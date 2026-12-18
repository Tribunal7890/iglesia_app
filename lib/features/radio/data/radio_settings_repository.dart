import 'package:cloud_firestore/cloud_firestore.dart';

import '../domain/radio_settings.dart';

/// Unico punto de contacto con `settings/radio` en Firestore. Lectura
/// publica (la app la necesita sin iniciar sesion); la escritura la
/// restringen las reglas de Firestore a administradores autorizados.
class RadioSettingsRepository {
  RadioSettingsRepository(this._firestore);

  final FirebaseFirestore _firestore;

  DocumentReference<Map<String, dynamic>> get _doc =>
      _firestore.collection('settings').doc('radio');

  /// Tiempo real: emite `null` si el documento todavia no existe.
  Stream<RadioSettings?> watchRadioSettings() {
    return _doc.snapshots().map(RadioSettings.fromSnapshot);
  }

  Future<void> saveStreamUrls(String streamUrls, String updatedByUid) {
    return _doc.set({
      'streamUrls': streamUrls,
      'updatedAt': FieldValue.serverTimestamp(),
      'updatedBy': updatedByUid,
    }, SetOptions(merge: true));
  }
}
