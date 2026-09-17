import 'dart:developer' as developer;

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_constants.dart';
import '../../core/router/app_router.dart';
import '../../core/router/app_routes.dart';

/// Maneja todo lo relacionado a Firebase Cloud Messaging.
///
/// Deliberadamente simple: no usa notificaciones locales ni estado propio
/// en Riverpod. Solo pide permiso, se suscribe al topic del Live, y cubre
/// los 3 casos que pide la especificacion:
/// - App abierta (foreground): la UI ya se actualiza sola via Firestore;
///   solo se deja un log/hook para un aviso visual futuro si hiciera falta.
/// - App en segundo plano y el usuario toca la notificacion.
/// - App cerrada y el usuario la abre tocando la notificacion.
///
/// En ambos casos de "toque", navega directamente a Home (donde ahora
/// vive el Live embebido; ya no existe una ruta /live separada).
class FcmService {
  FcmService(this._container);

  /// Se usa `ProviderContainer` (en vez de un `WidgetRef`) porque este
  /// servicio se inicializa en `main()`, antes de que exista un
  /// `BuildContext`/arbol de widgets.
  final ProviderContainer _container;

  Future<void> initialize() async {
    final messaging = FirebaseMessaging.instance;

    await messaging.requestPermission();
    await messaging.subscribeToTopic(AppConstants.fcmTopicLive);

    FirebaseMessaging.onMessage.listen(_handleForegroundMessage);
    FirebaseMessaging.onMessageOpenedApp.listen(_handleNotificationTap);

    final initialMessage = await messaging.getInitialMessage();
    if (initialMessage != null) {
      _handleNotificationTap(initialMessage);
    }
  }

  void _handleForegroundMessage(RemoteMessage message) {
    developer.log(
      'Notificacion recibida con la app abierta: ${message.notification?.title}',
      name: 'FcmService',
    );
    // La pantalla de inicio ya reacciona sola al cambio en Firestore.
    // Si mas adelante se quiere un aviso visual (SnackBar, banner) con
    // la app abierta, este es el lugar para agregarlo.
  }

  /// Decide a donde navegar segun el `type` de la notificacion
  /// (`data.type`, ver `liveNotify.ts` del lado de Cloud Functions).
  /// Hoy "live" y "general" (Etapa 7, notificaciones manuales) llevan
  /// al mismo lugar porque el Live vive embebido en el Home -- el
  /// switch queda preparado para el dia que haya pantallas distintas
  /// por tipo, sin tener que reescribir este metodo.
  void _handleNotificationTap(RemoteMessage message) {
    final type = message.data['type'] as String?;

    switch (type) {
      case 'live':
      case 'general':
      default:
        _goToHome();
    }
  }

  void _goToHome() {
    _container.read(appRouterProvider).go(AppRoutes.home);
  }
}

/// Handler de mensajes en background. Debe ser una funcion de nivel
/// superior (no un metodo de clase) porque Firebase la ejecuta en un
/// isolate separado cuando la app esta en segundo plano o cerrada.
///
/// Se registra en `main()` con `FirebaseMessaging.onBackgroundMessage(...)`
/// antes de `runApp`. Los mensajes de tipo "notification" ya los muestra
/// el sistema operativo automaticamente; este handler queda preparado
/// para si mas adelante se necesita procesar datos adicionales del
/// mensaje mientras la app esta cerrada.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  developer.log(
    'Notificacion recibida en background: ${message.notification?.title}',
    name: 'FcmService',
  );
}
