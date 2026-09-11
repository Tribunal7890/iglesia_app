import 'package:cloud_firestore/cloud_firestore.dart';

/// Documento en Firestore: `admins/{uid}`.
///
/// Que alguien haya iniciado sesion con Google (Firebase Auth) NO
/// significa que sea administrador -- eso lo determina la EXISTENCIA y
/// el contenido de este documento, no la autenticacion en si. Ver
/// `AdminRepository`.
class AdminUser {
  const AdminUser({
    required this.uid,
    required this.email,
    required this.name,
    required this.photoUrl,
    required this.active,
    required this.role,
  });

  final String uid;
  final String email;
  final String name;
  final String photoUrl;
  final bool active;

  /// Por ahora solo se usa "admin". El campo ya existe en el modelo para
  /// no tener que migrar el documento despues, pero todavia no se
  /// implementan permisos distintos por rol (eso es trabajo futuro, no
  /// pedido en esta etapa).
  final String role;

  bool get isAuthorized => active && role.isNotEmpty;

  factory AdminUser.fromMap(String uid, Map<String, dynamic> map) {
    return AdminUser(
      uid: uid,
      email: (map['email'] as String?) ?? '',
      name: (map['name'] as String?) ?? '',
      photoUrl: (map['photoUrl'] as String?) ?? '',
      active: (map['active'] as bool?) ?? false,
      role: (map['role'] as String?) ?? '',
    );
  }

  static AdminUser? fromSnapshot(DocumentSnapshot<Map<String, dynamic>> snap) {
    final data = snap.data();
    if (data == null) return null;
    return AdminUser.fromMap(snap.id, data);
  }
}
