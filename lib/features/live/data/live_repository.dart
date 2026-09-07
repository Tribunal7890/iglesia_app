import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/constants/app_constants.dart';
import '../domain/live_info.dart';

/// Unico punto de contacto con Firestore para todo lo relacionado al Live.
///
/// Deliberadamente simple: un solo documento (`live/current`) que una
/// Cloud Function ira actualizando mas adelante. No hay queries complejas
/// ni paginacion porque no hacen falta para este caso de uso.
class LiveRepository {
  LiveRepository(this._firestore);

  final FirebaseFirestore _firestore;

  DocumentReference<Map<String, dynamic>> get _liveDoc => _firestore
      .collection(AppConstants.liveCollection)
      .doc(AppConstants.liveDocId);

  /// Stream en tiempo real del Live actual.
  /// Emite `null` si el documento no existe todavia.
  Stream<LiveInfo?> watchCurrentLive() {
    return _liveDoc.snapshots().map(LiveInfo.fromSnapshot);
  }
}
