import 'dart:async';
import 'dart:developer' as developer;

import 'package:audio_service/audio_service.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/constants/app_constants.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_mode_provider.dart';
import 'features/radio/application/radio_audio_handler.dart';
import 'features/radio/application/radio_providers.dart';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'features/admin/application/auth_service.dart';
import 'features/notifications/fcm_service.dart';
import 'firebase_options.dart';

/// Permite mostrar un SnackBar desde `FcmService` (una notificacion
/// puede llegar en cualquier pantalla, sin un `BuildContext` propio a
/// mano) superpuesto sobre lo que sea que se este mostrando en ese
/// momento. Se ancla directamente en `MaterialApp.router` mas abajo.
final rootScaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Firebase, FCM, Google Sign-In y el resto de este bloque se activan
  // juntos una vez completada la configuracion real del proyecto (ver
  // README: "Configurar Firebase" y "Etapa 1: Google Sign-In").
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
  await AuthService.ensureGoogleSignInInitialized();

  _configureForLowEndDevices();

  final prefs = await SharedPreferences.getInstance();
  final radioHandler = await _initRadio();

  // Se crea el ProviderContainer explicitamente (en vez de dejar que
  // ProviderScope lo cree internamente) porque FcmService necesita leer
  // el router antes de que exista un arbol de widgets, para poder
  // navegar a Home al abrir la app desde una notificacion. Tambien es
  // donde se inyecta la instancia real de SharedPreferences (ya
  // cargada) para el provider del tema.
  final container = ProviderContainer(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      radioHandlerProvider.overrideWithValue(radioHandler),
    ],
  );

  await FcmService(container, rootScaffoldMessengerKey).initialize();

  // La RADIO es el modo predeterminado y arranca sola al abrir la app:
  // se empieza a conectar ya mismo (mientras se muestra el splash). No
  // se espera el resultado (`unawaited`) para no demorar el inicio; la
  // pantalla muestra "Conectando..." hasta que haya audio. YouTube NO se
  // carga aca: solo existe en modo TV.
  unawaited(container.read(radioControllerProvider).play());

  runApp(
    UncontrolledProviderScope(
      container: container,
      child: const IglesiaApp(),
    ),
  );
}

/// Inicia el servicio de audio de la radio (segundo plano + notificacion
/// multimedia). Si falla -- tipicamente porque falta configuracion nativa
/// en AndroidManifest.xml / MainActivity, ver README -- NO se corta el
/// arranque de la app: se registra el error y la radio queda en estado
/// de error, pero el resto (TV, redes, panel) sigue funcionando.
Future<RadioAudioHandler?> _initRadio() async {
  try {
    return await AudioService.init<RadioAudioHandler>(
      builder: () => RadioAudioHandler(),
      config: const AudioServiceConfig(
        androidNotificationChannelId: AppConstants.radioNotificationChannelId,
        androidNotificationChannelName:
            AppConstants.radioNotificationChannelName,
        androidNotificationIcon: AppConstants.radioNotificationIcon,
        // El servicio sigue en primer plano aunque se pause: en
        // Android 12+ no se puede volver a iniciar un servicio en
        // primer plano desde segundo plano, y reanudar desde la
        // notificacion o un auricular fallaria. El usuario la cierra
        // con el boton "Detener".
        androidStopForegroundOnPause: false,
        androidNotificationOngoing: false,
      ),
    );
  } catch (error, stackTrace) {
    developer.log(
      'No se pudo iniciar el servicio de audio de la radio',
      name: 'main',
      error: error,
      stackTrace: stackTrace,
    );
    return null;
  }
}

/// Ajustes pensados para que la app se mantenga liviana en telefonos
/// antiguos o de bajos recursos.
void _configureForLowEndDevices() {
  // Limita cuanta memoria puede usar el cache de imagenes decodificadas.
  // El valor por defecto de Flutter (100 MB) puede ser demasiado para
  // equipos de gama baja.
  PaintingBinding.instance.imageCache.maximumSizeBytes = 50 << 20; // 50 MB
  PaintingBinding.instance.imageCache.maximumSize = 100; // # de imagenes

  // Suaviza el reenvio de eventos de puntero (touch) en pantallas con
  // tasa de refresco variable, sin costo extra en equipos simples.
  GestureBinding.instance.resamplingEnabled = true;
}

class IglesiaApp extends ConsumerWidget {
  const IglesiaApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    final themeMode = ref.watch(themeModeProvider);

    return MaterialApp.router(
      title: 'Iglesia',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      routerConfig: router,
      scaffoldMessengerKey: rootScaffoldMessengerKey,
    );
  }
}
