import 'package:cloud_firestore/cloud_firestore.dart';

/// Documento de Firestore `settings/radio`.
///
/// ```json
/// {
///   "streamUrls": "https://servidor1.com/stream, https://servidor2.com/stream",
///   "updatedAt": <Timestamp>,
///   "updatedBy": "<uid del administrador>"
/// }
/// ```
///
/// `streamUrls` es UN solo campo de texto con las URLs separadas por
/// comas, en orden de prioridad: la app prueba primero la primera y, si
/// falla, pasa a la siguiente (ver `RadioAudioHandler`).
class RadioSettings {
  const RadioSettings({
    required this.streamUrls,
    this.updatedAt,
    this.updatedBy,
  });

  /// Texto tal cual lo escribio el administrador.
  final String streamUrls;
  final DateTime? updatedAt;
  final String? updatedBy;

  /// URLs validas, en orden, sin repetidas.
  List<String> get urls => parseRadioUrls(streamUrls).valid;

  factory RadioSettings.fromMap(Map<String, dynamic> map) {
    return RadioSettings(
      streamUrls: (map['streamUrls'] as String?) ?? '',
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate(),
      updatedBy: map['updatedBy'] as String?,
    );
  }

  /// `null` si el documento todavia no existe.
  static RadioSettings? fromSnapshot(
    DocumentSnapshot<Map<String, dynamic>> snap,
  ) {
    final data = snap.data();
    if (data == null) return null;
    return RadioSettings.fromMap(data);
  }
}

/// Resultado de interpretar el campo de URLs.
class ParsedRadioUrls {
  const ParsedRadioUrls({required this.valid, required this.invalid});

  /// URLs `http://` o `https://` bien formadas, en el orden escrito y sin
  /// repetidas.
  final List<String> valid;

  /// Entradas descartadas (para avisarle al administrador).
  final List<String> invalid;
}

/// Separa el texto por comas y valida cada URL.
///
/// Solo se aceptan `http` y `https`: esto evita que un valor mal escrito
/// (o un esquema raro como `file://`) llegue al reproductor. Limitacion:
/// una URL no puede contener comas, porque la coma es el separador.
ParsedRadioUrls parseRadioUrls(String raw) {
  final valid = <String>[];
  final invalid = <String>[];

  for (final part in raw.split(',')) {
    final candidate = part.trim();
    if (candidate.isEmpty) continue;

    final uri = Uri.tryParse(candidate);
    final ok = uri != null &&
        (uri.scheme == 'http' || uri.scheme == 'https') &&
        uri.host.isNotEmpty &&
        !candidate.contains(RegExp(r'\s'));

    if (!ok) {
      invalid.add(candidate);
    } else if (!valid.contains(candidate)) {
      valid.add(candidate);
    }
  }

  return ParsedRadioUrls(valid: valid, invalid: invalid);
}
