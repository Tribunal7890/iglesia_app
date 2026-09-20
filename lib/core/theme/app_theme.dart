import 'package:flutter/material.dart';

/// Tema Material 3 de la aplicacion.
///
/// Pensado para rendir bien en dispositivos de gama baja:
/// - Sin gradientes ni sombras pesadas por defecto.
/// - Transiciones de pagina simples (ver AppRouter).
/// - Colores generados desde una unica semilla (ColorScheme.fromSeed),
///   evitando definir decenas de colores a mano.
class AppTheme {
  AppTheme._();

  /// Color semilla de la iglesia. Ajustar segun la identidad visual real.
  static const Color _seedColor = Color(0xFF1E3A5F);

  static ThemeData get light {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: _seedColor,
      brightness: Brightness.light,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colorScheme.surface,
      appBarTheme: AppBarTheme(
        backgroundColor: colorScheme.surface,
        foregroundColor: colorScheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 1,
        centerTitle: true,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: colorScheme.surfaceContainer,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      // Evita animaciones de splash pesadas en listas largas.
      splashFactory: InkSparkle.splashFactory,
      visualDensity: VisualDensity.standard,
    );
  }

  static ThemeData get dark {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: _seedColor,
      brightness: Brightness.dark,
    );

    return light.copyWith(
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colorScheme.surface,
      appBarTheme: light.appBarTheme.copyWith(
        backgroundColor: colorScheme.surface,
        foregroundColor: colorScheme.onSurface,
      ),
      cardTheme: light.cardTheme.copyWith(
        color: colorScheme.surfaceContainer,
      ),
    );
  }
}
