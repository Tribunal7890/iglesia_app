import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/constants/app_constants.dart';
import '../domain/live_info.dart';

/// Unico punto de contacto con Firestore para todo lo relacionado al Live.
///
/// Deliberadamente simple: un solo documento (`live/current`). Lo
/// escriben dos caminos distintos -- la Cloud Function automatica
/// (`checkYoutubeLive`, YouTube Data API) y el panel administrativo
/// (configuracion manual, Etapa 5) -- ambos al mismo documento.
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

  /// Configuracion manual del Live desde el panel administrativo. La
  /// regla de Firestore (`isAdmin()`) es la que realmente protege esto
  /// -- este metodo no verifica permisos por su cuenta.
  ///
  /// `startedAt` solo se actualiza si `isLive` es `true` Y el video
  /// cambio respecto al que ya estaba guardado (mismo criterio que usa
  /// la Cloud Function automatica, para no pisar la hora de inicio real
  /// cada vez que el admin solo cambia el titulo).
  Future<void> saveLiveSettings({
    required String videoId,
    required String title,
    required String description,
    required String thumbnailUrl,
    required bool isLive,
    required bool notifyUsers,
    DateTime? scheduledAt,
    bool isNewVideo = false,
  }) {
    final now = FieldValue.serverTimestamp();

    return _liveDoc.set({
      'videoId': videoId,
      'liveUrl': videoId.isNotEmpty
          ? 'https://www.youtube.com/watch?v=$videoId'
          : '',
      'title': title,
      'description': description,
      'thumbnail': thumbnailUrl,
      'isLive': isLive,
      'notifyUsers': notifyUsers,
      'scheduledAt': scheduledAt != null ? Timestamp.fromDate(scheduledAt) : null,
      'updatedAt': now,
      if (isLive && isNewVideo) 'startedAt': now,
    }, SetOptions(merge: true));
  }

  /// "Finalizar transmisión": solo apaga `isLive`, sin borrar el resto
  /// de los datos (no se guarda historial, tal como pediste).
  Future<void> finalizeLive() {
    return _liveDoc.set({
      'isLive': false,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }
}
