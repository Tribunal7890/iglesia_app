import 'package:cloud_firestore/cloud_firestore.dart';

/// Modelo del documento de Firestore que representa el Live actual.
///
/// Estructura del documento en Firestore (coleccion `live`, doc `current`,
/// ver [AppConstants.liveCollection] / [AppConstants.liveDocId]):
///
/// ```json
/// {
///   "videoId": "dQw4w9WgXcQ",
///   "liveUrl": "https://www.youtube.com/watch?v=dQw4w9WgXcQ",
///   "title": "Culto Domingo 10am",
///   "thumbnail": "https://i.ytimg.com/vi/dQw4w9WgXcQ/hqdefault.jpg",
///   "isLive": true,
///   "startedAt": <Timestamp>,
///   "updatedAt": <Timestamp>
/// }
/// ```
///
/// Este documento lo escribira mas adelante una Cloud Function; por ahora
/// se crea manualmente en la consola de Firebase como dato de prueba.
class LiveInfo {
  const LiveInfo({
    required this.videoId,
    required this.liveUrl,
    required this.title,
    required this.thumbnail,
    required this.isLive,
    this.startedAt,
    this.updatedAt,
  });

  final String videoId;
  final String liveUrl;
  final String title;
  final String thumbnail;
  final bool isLive;
  final DateTime? startedAt;
  final DateTime? updatedAt;

  factory LiveInfo.fromMap(Map<String, dynamic> map) {
    return LiveInfo(
      videoId: (map['videoId'] as String?) ?? '',
      liveUrl: (map['liveUrl'] as String?) ?? '',
      title: (map['title'] as String?) ?? '',
      thumbnail: (map['thumbnail'] as String?) ?? '',
      isLive: (map['isLive'] as bool?) ?? false,
      startedAt: (map['startedAt'] as Timestamp?)?.toDate(),
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate(),
    );
  }

  /// `null` si el documento no existe o no trae datos.
  static LiveInfo? fromSnapshot(DocumentSnapshot<Map<String, dynamic>> snap) {
    final data = snap.data();
    if (data == null) return null;
    return LiveInfo.fromMap(data);
  }
}
