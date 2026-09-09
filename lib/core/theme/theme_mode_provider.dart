import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/app_constants.dart';

/// Se sobreescribe en `main()` con la instancia real de SharedPreferences
/// (ya cargada de forma asincrona antes de `runApp`). Ningun otro lugar
/// del proyecto necesita SharedPreferences todavia; si en el futuro hace
/// falta, se reutiliza este mismo provider.
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError(
    'sharedPreferencesProvider debe sobreescribirse en main() antes de runApp',
  );
});

/// Estado del tema de la app, persistido localmente.
///
/// Simple a proposito: un StateNotifier con un solo valor (ThemeMode),
/// sin mas capas. Lee la preferencia guardada al crearse, y la vuelve a
/// guardar cada vez que el usuario la cambia desde Configuracion.
class ThemeModeNotifier extends StateNotifier<ThemeMode> {
  ThemeModeNotifier(this._prefs) : super(_readInitial(_prefs));

  final SharedPreferences _prefs;

  static ThemeMode _readInitial(SharedPreferences prefs) {
    final saved = prefs.getString(AppConstants.themeModePrefsKey);
    return switch (saved) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = mode;
    await _prefs.setString(AppConstants.themeModePrefsKey, mode.name);
  }

  /// Switch de "Modo oscuro" en Configuracion: solo alterna entre claro y
  /// oscuro (no expone `system` en la UI, para mantener el control simple
  /// que pide el diseño).
  bool get isDark => state == ThemeMode.dark;

  Future<void> toggleDark(bool enabled) {
    return setThemeMode(enabled ? ThemeMode.dark : ThemeMode.light);
  }
}

final themeModeProvider =
    StateNotifierProvider<ThemeModeNotifier, ThemeMode>((ref) {
  return ThemeModeNotifier(ref.watch(sharedPreferencesProvider));
});
