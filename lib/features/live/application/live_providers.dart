import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/live_repository.dart';
import '../domain/live_state.dart';

/// Instancia de Firestore. Un unico provider para toda la app; si en el
/// futuro hace falta otro feature con Firestore, reutiliza este mismo
/// provider en vez de crear una instancia nueva.
final firestoreProvider = Provider<FirebaseFirestore>((ref) {
  return FirebaseFirestore.instance;
});

final liveRepositoryProvider = Provider<LiveRepository>((ref) {
  return LiveRepository(ref.watch(firestoreProvider));
});

/// Stream crudo del documento del Live (AsyncValue<LiveInfo?> lo maneja
/// Riverpod automaticamente: loading / data / error).
final liveInfoStreamProvider = StreamProvider.autoDispose((ref) {
  return ref.watch(liveRepositoryProvider).watchCurrentLive();
});

/// Estado ya interpretado para la UI: loading / activo / inactivo / error.
/// La pantalla del Live solo necesita hacer `switch` sobre esto, sin
/// preocuparse por AsyncValue ni por el significado de `isLive`.
final liveStateProvider = Provider.autoDispose<LiveState>((ref) {
  final async = ref.watch(liveInfoStreamProvider);

  return async.when(
    loading: () => const LiveLoading(),
    error: (error, stackTrace) => LiveError(error.toString()),
    data: (info) {
      if (info == null || !info.isLive) return const LiveInactive();
      return LiveActive(info);
    },
  );
});
