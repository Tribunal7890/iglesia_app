import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_mode_provider.dart';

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

  // Se crea el ProviderContainer explicitamente (en vez de dejar que
  // ProviderScope lo cree internamente) porque FcmService necesita leer
  // el router antes de que exista un arbol de widgets, para poder
  // navegar a Home al abrir la app desde una notificacion. Tambien es
  // donde se inyecta la instancia real de SharedPreferences (ya
  // cargada) para el provider del tema.
  final container = ProviderContainer(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
    ],
  );

  await FcmService(container, rootScaffoldMessengerKey).initialize();

  runApp(
    UncontrolledProviderScope(
      container: container,
      child: const IglesiaApp(),
    ),
  );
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
