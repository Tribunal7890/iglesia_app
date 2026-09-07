import 'live_info.dart';

/// Estados posibles al consultar el Live actual.
///
/// Sealed class de Dart 3: el `switch` sobre este tipo es exhaustivo,
/// asi que el compilador avisa si falta manejar algun caso en la UI.
sealed class LiveState {
  const LiveState();
}

class LiveLoading extends LiveState {
  const LiveLoading();
}

/// Hay un Live activo (`isLive == true` en Firestore).
class LiveActive extends LiveState {
  const LiveActive(this.info);
  final LiveInfo info;
}

/// Firestore respondio correctamente pero no hay transmision activa
/// (el documento no existe, o `isLive == false`).
class LiveInactive extends LiveState {
  const LiveInactive();
}

class LiveError extends LiveState {
  const LiveError(this.message);
  final String message;
}
