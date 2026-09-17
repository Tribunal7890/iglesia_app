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
      seedColor: AppColors.cardSurface,
      primary: AppColors.primaryBlue,
      secondary: AppColors.fireGold,
      surface: AppColors.bgSurface,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.bgSurface,
      // fontFamily: 'serif',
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
      seedColor: AppColorsDark.cardSurface,
      primary: AppColorsDark.primaryBlue,
      secondary: AppColorsDark.fireGold,
      surface: AppColorsDark.bgSurface,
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

class AppColors {
  static const Color primaryBlue = Color(0xFF0D284E); // Azul celestial profundo
  static const Color fireGold = Color(0xFFD97706); // Dorado fuego y unción
  static const Color liveRed = Color(0xFFE11D48); // Rojo vivo para tag EN VIVO
  static const Color bgSurface = Color(0xFFFCF9F3); // Crema suave / marfil
  static const Color cardSurface = Colors.white;
  static const Color textMain = Color(0xFF1E293B); // Gris oscuro legible
  static const Color textMuted = Color(0xFF64748B); // Gris secundario
  static const Color borderLight = Color(0xFFE2E8F0);
  static const Color greenWhatsApp = Color(0xFF25D366);
  static const Color liveYoutube = Color(0xFFE11D48); // Rojo vivo para tag EN VIVO
  static const Color liveFacebook = Color(0xFF1877F2); // Azul Facebook
  static const Color shadow = Color(0xFFEDE7DC);
}

class AppColorsDark {
  static const Color primaryBlue = Color(0xFF4F8CC9);
  static const Color fireGold = Color(0xFFF59E0B);
  static const Color liveRed = Color(0xFFFB7185);
  static const Color bgSurface = Color(0xFF0F172A);
  static const Color cardSurface = Color(0xFF1E293B);
  static const Color textMain = Color(0xFFF1F5F9);
  static const Color textMuted = Color(0xFF94A3B8);
  static const Color borderLight = Color(0xFF334155);
  static const Color greenWhatsApp = Color(0xFF25D366);
}
