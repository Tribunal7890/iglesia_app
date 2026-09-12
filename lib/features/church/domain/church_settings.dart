import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:iglesia_app/core/constants/app_constants.dart';

/// Documento en Firestore: `settings/church`.
///
/// Informacion general de la iglesia, editable desde el panel
/// administrativo (Etapa 4). La app publica solo LEE de aca.
class ChurchSettings {
  const ChurchSettings({
    required this.churchName,
    required this.description,
    required this.logoUrl,
    required this.bannerUrl,
    required this.phone,
    required this.whatsapp,
    required this.email,
    required this.address,
    required this.website,
    this.updatedAt,
    this.updatedBy,
  });

  final String churchName;
  final String description;
  final String logoUrl;
  final String bannerUrl;
  final String phone;
  final String whatsapp;
  final String email;
  final String address;
  final String website;
  final DateTime? updatedAt;
  final String? updatedBy;

  factory ChurchSettings.fromMap(Map<String, dynamic> map) {
    return ChurchSettings(
      churchName: (map['churchName'] as String?) ?? '',
      description: (map['description'] as String?) ?? '',
      logoUrl: (map['logoUrl'] as String?) ?? '',
      bannerUrl: (map['bannerUrl'] as String?) ?? '',
      phone: (map['phone'] as String?) ?? '',
      whatsapp: (map['whatsapp'] as String?) ?? '',
      email: (map['email'] as String?) ?? '',
      address: (map['address'] as String?) ?? '',
      website: (map['website'] as String?) ?? '',
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate(),
      updatedBy: map['updatedBy'] as String?,
    );
  }

  /// `null` si el documento todavia no existe (por ejemplo, antes de que
  /// un administrador lo configure por primera vez). La UI publica debe
  /// manejar ese caso mostrando valores por defecto, no un error.
  static ChurchSettings? fromSnapshot(
    DocumentSnapshot<Map<String, dynamic>> snap,
  ) {
    final data = snap.data();
    if (data == null) return null;
    return ChurchSettings.fromMap(data);
  }

  Map<String, dynamic> toMap() {
    return {
      'churchName': churchName,
      'description': description,
      'logoUrl': logoUrl,
      'bannerUrl': bannerUrl,
      'phone': phone,
      'whatsapp': whatsapp,
      'email': email,
      'address': address,
      'website': website,
    };
  }
}
