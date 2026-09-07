import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';

import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Firebase se activa aqui cuando se agregue la configuracion real
  // del proyecto (ver firebase_options.dart / instrucciones en README).
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  _configureForLowEndDevices();

  runApp(const ProviderScope(child: IglesiaApp()));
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

    return MaterialApp.router(
      title: 'Iglesia',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      routerConfig: router,
    );
  }
}
