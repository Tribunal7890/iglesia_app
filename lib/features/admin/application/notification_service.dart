import 'package:cloud_functions/cloud_functions.dart';

/// Invoca la Cloud Function callable `sendManualNotification`.
///
/// No llama a FCM directamente ni maneja credenciales: el paquete
/// `cloud_functions` adjunta automaticamente el token de Firebase Auth
/// del admin ya autenticado, y la verificacion real de permisos vive
/// del lado del servidor (ver `functions/src/sendNotification.ts`).
class NotificationService {
  NotificationService(this._functions);

  final FirebaseFunctions _functions;

  Future<void> sendManualNotification({
    required String title,
    required String message,
  }) async {
    final callable = _functions.httpsCallable('sendManualNotification');
    await callable.call<Map<String, dynamic>>({
      'title': title,
      'message': message,
    });
  }
}
