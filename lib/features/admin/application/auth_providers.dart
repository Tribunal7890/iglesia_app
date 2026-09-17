import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../live/application/live_providers.dart' show firestoreProvider;
import '../data/admin_repository.dart';
import '../domain/admin_auth_state.dart';
import 'auth_service.dart';

final firebaseAuthProvider = Provider<FirebaseAuth>((ref) {
  return FirebaseAuth.instance;
});

final authServiceProvider = Provider<AuthService>((ref) {
  return AuthService(ref.watch(firebaseAuthProvider));
});

/// Reutiliza `firestoreProvider` ya definido para el Live, en vez de
/// crear otra instancia de Firestore.
final adminRepositoryProvider = Provider<AdminRepository>((ref) {
  return AdminRepository(ref.watch(firestoreProvider));
});

/// Estado crudo de Firebase Auth (quien esta autenticado, si alguien).
final authStateChangesProvider = StreamProvider<User?>((ref) {
  return ref.watch(authServiceProvider).authStateChanges;
});

/// Estado ya interpretado: sin sesion / autenticado pero no autorizado /
/// autorizado. Se recalcula automaticamente cada vez que cambia
/// `authStateChangesProvider` (login, logout).
///
/// IMPORTANTE: no usa `await ref.watch(authStateChangesProvider.future)`
/// directamente. Ese patron espera el PROXIMO evento del stream, no el
/// valor ya en cache -- como `authStateChanges()` de Firebase solo
/// emite cuando la sesion cambia de verdad (no cada vez que se vuelve
/// a entrar a Administracion), la segunda entrada quedaba esperando un
/// evento que nunca llegaba (login infinito hasta reiniciar la app).
/// Por eso primero se revisa si ya hay un valor en cache
/// (`authAsync.hasValue`) y se usa directamente; solo se espera el
/// primer evento real en el arranque en frio, cuando todavia no hay
/// ningun valor.
final adminAuthStateProvider = FutureProvider<AdminAuthState>((ref) async {
  final authAsync = ref.watch(authStateChangesProvider);

  if (authAsync.hasError) {
    throw authAsync.error!;
  }

  final user = authAsync.hasValue
      ? authAsync.value
      : await ref.watch(authStateChangesProvider.future);

  if (user == null) return const AdminSignedOut();

  final admin = await ref.watch(adminRepositoryProvider).fetchAdmin(user.uid);

  return (admin != null && admin.isAuthorized)
      ? AdminAuthorized(admin)
      : const AdminUnauthorized();
});
