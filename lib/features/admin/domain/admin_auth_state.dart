import 'admin_user.dart';

/// Estados de autorizacion administrativa.
///
/// Deliberadamente NO incluye loading/error como variantes propias (a
/// diferencia de `LiveState`): esto vive detras de un `FutureProvider`,
/// asi que loading/error ya los da `AsyncValue` de forma nativa. Aca
/// solo importan los 3 resultados posibles una vez que se sabe si hay
/// alguien autenticado y si es administrador.
sealed class AdminAuthState {
  const AdminAuthState();
}

/// Nadie ha iniciado sesion (o cerro sesion).
class AdminSignedOut extends AdminAuthState {
  const AdminSignedOut();
}

/// Inicio sesion con Google, pero esa cuenta no esta en `admins/{uid}`
/// (o esta pero `active == false`). Autenticacion no es autorizacion.
class AdminUnauthorized extends AdminAuthState {
  const AdminUnauthorized();
}

/// Autenticado Y autorizado.
class AdminAuthorized extends AdminAuthState {
  const AdminAuthorized(this.admin);
  final AdminUser admin;
}
