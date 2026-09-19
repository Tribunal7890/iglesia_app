import 'dart:developer' as developer;

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_constants.dart';
import '../../core/router/app_router.dart';
import '../../core/router/app_routes.dart';

/// Maneja todo lo relacionado a Firebase Cloud Messaging.
///
/// Deliberadamente simple: no usa notificaciones locales para MOSTRAR
/// avisos (eso lo sigue haciendo FCM por su cuenta) ni estado propio en
/// Riverpod. `flutter_local_notifications` se usa unicamente para crear
/// el canal de Android de importancia alta (ver `_createAndroidChannel`)
/// -- sin eso, Android muestra las notificaciones con prioridad normal
/// (solo en la barra de estado) en vez de como "heads-up" arriba de la
/// pantalla, que es lo que se espera de una notificacion push moderna.
///
/// Cubre los 3 casos que pide la especificacion:
/// - App abierta (foreground): muestra un SnackBar tocable superpuesto,
///   sin navegar solo ni interrumpir la pantalla actual (ver
///   `_handleForegroundMessage`).
/// - App en segundo plano y el usuario toca la notificacion.
/// - App cerrada y el usuario la abre tocando la notificacion.
///
/// En ambos casos de "toque" (la notificacion del sistema, o el
/// SnackBar en foreground), navega directamente a Home (donde ahora
/// vive el Live embebido; ya no existe una ruta /live separada).
class FcmService {
  FcmService(this._container, this._scaffoldMessengerKey);

  /// Se usa `ProviderContainer` (en vez de un `WidgetRef`) porque este
  /// servicio se inicializa en `main()`, antes de que exista un
  /// `BuildContext`/arbol de widgets.
  final ProviderContainer _container;

  /// Mismo motivo: se necesita mostrar un SnackBar desde afuera del
  /// arbol de widgets (un mensaje en foreground puede llegar en
  /// cualquier pantalla). Este key esta anclado directamente en
  /// `MaterialApp.router` (ver `main.dart`), asi el SnackBar se
  /// superpone sobre lo que sea que se este mostrando en ese momento,
  /// sin necesitar el `BuildContext` de una pantalla en particular.
  final GlobalKey<ScaffoldMessengerState> _scaffoldMessengerKey;

  Future<void> initialize() async {
    await _createAndroidChannel();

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

  /// Crea (o actualiza) el canal de notificacion de Android con
  /// `Importance.high`. Debe existir en el dispositivo ANTES de que
  /// llegue un mensaje que lo referencie por id -- por eso se llama al
  /// arrancar la app, no al recibir la primera notificacion. Las
  /// Cloud Functions (`liveNotify.ts`, `sendNotification.ts`) envian
  /// cada mensaje con `android.notification.channelId` apuntando a este
  /// mismo id (`AppConstants.fcmAndroidChannelId`); si no coincidieran,
  /// Android usaria su canal por defecto (prioridad normal) en vez de
  /// este. No tiene efecto en iOS (ahi la prioridad se maneja distinto,
  /// vía APNs, sin canales).
  Future<void> _createAndroidChannel() async {
    final plugin = FlutterLocalNotificationsPlugin();

    // Paso que faltaba: sin esta inicializacion,
    // `resolvePlatformSpecificImplementation` devuelve `null` (sin
    // ningun error visible), y `createNotificationChannel` de abajo se
    // salta en silencio -- el canal nunca llega a crearse. El icono que
    // se pasa aca es solo el requerido por esta llamada de
    // inicializacion (no afecta al icono real de las notificaciones de
    // FCM, que se configura aparte, a nivel nativo de Android).
    await plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ),
    );

    const channel = AndroidNotificationChannel(
      AppConstants.fcmAndroidChannelId,
      AppConstants.fcmAndroidChannelName,
      description: AppConstants.fcmAndroidChannelDescription,
      importance: Importance.high,
    );

    await plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);
  }

  /// Con la app abierta, no se navega solo ni se interrumpe la
  /// pantalla actual -- se muestra un SnackBar temporal superpuesto,
  /// que al tocarlo ejecuta la misma accion que tocar la notificacion
  /// del sistema (`_handleNotificationTap`). Si el usuario no lo toca,
  /// se cierra solo despues de unos segundos y no pasa nada mas.
  void _handleForegroundMessage(RemoteMessage message) {
    developer.log(
      'Notificacion recibida con la app abierta: ${message.notification?.title}',
      name: 'FcmService',
    );

    final title = message.notification?.title;
    final body = message.notification?.body;
    if (title == null && body == null) return; // mensaje sin contenido visible

    final messengerState = _scaffoldMessengerKey.currentState;
    if (messengerState == null) return;

    messengerState
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 5),
          behavior: SnackBarBehavior.floating,
          content: InkWell(
            onTap: () {
              messengerState.hideCurrentSnackBar();
              _handleNotificationTap(message);
            },
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (title != null)
                  Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
                if (body != null) Text(body),
              ],
            ),
          ),
        ),
      );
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
