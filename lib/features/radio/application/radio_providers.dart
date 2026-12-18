import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../live/application/live_providers.dart' show firestoreProvider;
import '../data/radio_settings_repository.dart';
import '../domain/radio_settings.dart';
import '../domain/radio_state.dart';
import '../domain/radio_status.dart';
import 'radio_audio_handler.dart';
import 'radio_controller.dart';

/// Se sobreescribe en `main()` con el handler ya inicializado
/// (`AudioService.init` es asincrono y tiene que completarse antes de
/// `runApp`). `null` si el servicio de audio no pudo iniciarse.
final radioHandlerProvider = Provider<RadioAudioHandler?>((ref) => null);

/// Reutiliza el `firestoreProvider` que ya existe (no crea otra instancia).
final radioSettingsRepositoryProvider = Provider<RadioSettingsRepository>((
  ref,
) {
  return RadioSettingsRepository(ref.watch(firestoreProvider));
});

/// `settings/radio` en tiempo real (URLs que configura el administrador).
final radioSettingsProvider = StreamProvider<RadioSettings?>((ref) {
  return ref.watch(radioSettingsRepositoryProvider).watchRadioSettings();
});

/// Cuanto se espera, como maximo, a que Firestore entregue la
/// configuracion cuando la radio necesita conectarse (por ejemplo, al
/// abrir la app sin datos en cache). Pasado ese tiempo se usa la URL de
/// respaldo, para que la radio nunca quede esperando a Firestore.
const Duration _firestoreWait = Duration(seconds: 3);

/// Lista de URLs a probar, en orden. Se consulta en CADA conexion
/// (inicio, reanudar, recuperacion tras un corte), asi que los cambios del
/// administrador se aplican a la proxima conexion sin publicar una nueva
/// version. Si Firestore no responde, el documento no existe o no tiene
/// URLs validas, se usa `AppConstants.radioStreamUrl` como respaldo.
Future<List<String>> _resolveRadioUrls(Ref ref) async {
  try {
    var settings = ref.read(radioSettingsProvider);
    if (!settings.hasValue && !settings.hasError) {
      await ref.read(radioSettingsProvider.future).timeout(_firestoreWait);
      settings = ref.read(radioSettingsProvider);
    }
    final urls = settings.valueOrNull?.urls ?? const <String>[];
    if (urls.isNotEmpty) return urls;
  } catch (error, stackTrace) {
    developer.log(
      'No se pudo leer settings/radio; se usa la URL de respaldo',
      name: 'radio_providers',
      error: error,
      stackTrace: stackTrace,
    );
  }
  return const [AppConstants.radioStreamUrl];
}

final radioControllerProvider = Provider<RadioController>((ref) {
  return RadioController(
    ref.watch(radioHandlerProvider),
    () => _resolveRadioUrls(ref),
  );
});

/// Estado de la radio para la UI (conectando / en vivo / pausa / error,
/// servidor actual, si se puede adelantar/retroceder).
final radioStateProvider = StreamProvider<RadioState>((ref) async* {
  final handler = ref.watch(radioHandlerProvider);
  if (handler == null) {
    yield const RadioState(
      status: RadioStatus.error,
      message: 'El servicio de audio no está disponible en este dispositivo.',
    );
    return;
  }
  yield handler.state;
  yield* handler.stateStream;
});

/// Posicion de reproduccion, actualizada 1 vez por segundo y SOLO mientras
/// algun widget la esta mirando (autoDispose): no hay un timer corriendo
/// cuando la barra no esta en pantalla.
final radioPositionProvider = StreamProvider.autoDispose<RadioPosition>((
  ref,
) async* {
  final handler = ref.watch(radioHandlerProvider);
  if (handler == null) return;
  yield handler.currentPosition;
  yield* Stream.periodic(
    const Duration(seconds: 1),
    (_) => handler.currentPosition,
  );
});
