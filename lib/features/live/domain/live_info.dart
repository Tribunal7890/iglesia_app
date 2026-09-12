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
///   "description": "",
///   "thumbnail": "https://i.ytimg.com/vi/dQw4w9WgXcQ/hqdefault.jpg",
///   "isLive": true,
///   "notifyUsers": false,
///   "scheduledAt": <Timestamp o null>,
///   "startedAt": <Timestamp>,
///   "updatedAt": <Timestamp>
/// }
/// ```
///
/// Dos caminos pueden escribir este documento: la Cloud Function
/// automatica (`checkYoutubeLive`, consulta YouTube Data API) y el
/// panel administrativo (Etapa 5, configuracion manual) -- ambos
/// escriben al mismo lugar para que nunca haya dos fuentes de verdad
/// compitiendo sobre que Live esta activo.
class LiveInfo {
  const LiveInfo({
    required this.videoId,
    required this.liveUrl,
    required this.title,
    required this.thumbnail,
    required this.isLive,
    this.description = '',
    this.notifyUsers = false,
    this.scheduledAt,
    this.startedAt,
    this.updatedAt,
  });

  final String videoId;
  final String liveUrl;
  final String title;
  final String thumbnail;
  final bool isLive;
  final String description;
  final bool notifyUsers;
  final DateTime? scheduledAt;
  final DateTime? startedAt;
  final DateTime? updatedAt;

  factory LiveInfo.fromMap(Map<String, dynamic> map) {
    return LiveInfo(
      videoId: (map['videoId'] as String?) ?? '',
      liveUrl: (map['liveUrl'] as String?) ?? '',
      title: (map['title'] as String?) ?? '',
      thumbnail: (map['thumbnail'] as String?) ?? '',
      isLive: (map['isLive'] as bool?) ?? false,
      description: (map['description'] as String?) ?? '',
      notifyUsers: (map['notifyUsers'] as bool?) ?? false,
      scheduledAt: (map['scheduledAt'] as Timestamp?)?.toDate(),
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
