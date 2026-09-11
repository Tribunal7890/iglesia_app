import 'package:cloud_firestore/cloud_firestore.dart';

import '../domain/admin_user.dart';

/// Unico punto de contacto con la coleccion `admins` en Firestore.
///
/// Deliberadamente de solo lectura en esta etapa: en la Etapa 1 los
/// documentos de `admins/{uid}` se crean a mano desde Firebase Console
/// (ver README). Nada en la app puede escribir en esta coleccion --
/// eso tambien lo refuerzan las reglas de Firestore, no solo el hecho
/// de que este repository no tenga un metodo `set`.
class AdminRepository {
  AdminRepository(this._firestore);

  final FirebaseFirestore _firestore;

  static const _collection = 'admins';

  /// `null` si el usuario no esta en `admins` (o el documento no tiene
  /// datos). Que devuelva `null` no es un error: significa simplemente
  /// que esa cuenta de Google no es administrador.
  Future<AdminUser?> fetchAdmin(String uid) async {
    final snap = await _firestore.collection(_collection).doc(uid).get();
    return AdminUser.fromSnapshot(snap);
  }
}
