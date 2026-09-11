import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../live/application/live_providers.dart' show firestoreProvider;
import '../data/church_settings_repository.dart';
import '../domain/church_settings.dart';

/// Reutiliza `firestoreProvider` ya definido para el Live/Admin, en vez
/// de crear otra instancia de Firestore.
final churchSettingsRepositoryProvider = Provider<ChurchSettingsRepository>((ref) {
  return ChurchSettingsRepository(ref.watch(firestoreProvider));
});

/// `null` mientras carga o si el documento todavia no existe -- la UI
/// publica debe usar los valores de `AppConstants` como reserva en
/// ambos casos (ver `ChurchAppBar`, `SplashScreen`, `WelcomeSection`).
final churchSettingsProvider = StreamProvider<ChurchSettings?>((ref) {
  return ref.watch(churchSettingsRepositoryProvider).watchChurchSettings();
});
