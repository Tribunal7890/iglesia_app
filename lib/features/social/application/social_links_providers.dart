import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../live/application/live_providers.dart' show firestoreProvider;
import '../data/social_links_repository.dart';
import '../domain/social_link.dart';

/// Reutiliza `firestoreProvider` ya definido para el Live/Admin/Iglesia,
/// en vez de crear otra instancia de Firestore.
final socialLinksRepositoryProvider = Provider<SocialLinksRepository>((ref) {
  return SocialLinksRepository(ref.watch(firestoreProvider));
});

/// Lista de redes activas (`enabled == true` y con URL), en tiempo
/// real. La pantalla de Redes muestra todas; el Home filtra esta misma
/// lista a las 3 prioritarias (ver `SocialPriorityRow`) -- una sola
/// fuente de datos para ambas.
final socialLinksProvider = StreamProvider<List<SocialLink>>((ref) {
  return ref.watch(socialLinksRepositoryProvider).watchEnabledLinks();
});
