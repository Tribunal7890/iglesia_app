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
  // static const Color _seedColor = Color(0xFF1E3A5F);

  static ThemeData get light {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.primaryNavy,

      // Marca principal
      primary: AppColors.primaryNavy,
      onPrimary: Colors.white,

      // Dorado
      secondary: AppColors.goldAccent,
      onSecondary: Colors.white,

      // Fondo
      surface: AppColors.background,
      onSurface: AppColors.textPrimary,

      primaryContainer: AppColors.celestialBlueIcon,

      // Tarjetas
      surfaceContainer: AppColors.surfaceCard,
      surfaceContainerHigh: AppColors.surfaceCardLight,

      // Textos secundarios
      onSurfaceVariant: AppColors.textSecondary,

      // Bordes
      outlineVariant: AppColors.borderSubtle,

      //button
      secondaryFixed: AppColors.primaryNavy,
      onSecondaryFixed: Colors.white,

      // EN VIVO / errores
      error: AppColors.liveRed,
      onError: Colors.white,
      errorContainer: AppColors.liveBadgeBg,
      onErrorContainer: Colors.white,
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
      seedColor: AppColorsDark.primaryNavy,

      // Marca principal
      primary: AppColorsDark.primaryNavy,
      onPrimary: AppColorsDark.textPrimary,

      // Dorado
      secondary: AppColorsDark.goldAccent,
      onSecondary: Colors.black,

      // Fondo
      surface: AppColorsDark.background,
      onSurface: AppColorsDark.textPrimary,

      primaryContainer: AppColors.primaryNavy,

      surfaceContainerLow:AppColorsDark.surfaceCard,

      // Tarjetas
      surfaceContainer: AppColorsDark.surfaceCard,
      surfaceContainerHigh: AppColorsDark.surfaceCardLight,

      // Textos secundarios
      onSurfaceVariant: AppColorsDark.textSecondary,

      // Bordes
      outlineVariant: AppColorsDark.borderSubtle,

      //button
      secondaryFixed: AppColorsDark.goldAccent,
      onSecondaryFixed: Colors.black,

      // EN VIVO
      error: AppColorsDark.liveRed,
      onError: Colors.white,
      errorContainer: AppColorsDark.liveRed,
      onErrorContainer: Colors.white,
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
          padding: const EdgeInsets.symmetric(
            horizontal: 24,
            vertical: 14,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      splashFactory: InkSparkle.splashFactory,
      visualDensity: VisualDensity.standard,
    );
  }
}

class AppColors {
  // Fondos y Superficies
  static const Color background =
      Color.fromARGB(255, 255, 255, 255); // Crema marfil celestial suave
  static const Color surfaceCard =
      Color.fromARGB(255, 252, 252, 252); // Contenedor suave de tarjetas
  static const Color surfaceCardLight =
      Color(0xFFFAF7F2); // Variante clara para elementos anidados
  static const Color borderSubtle = Color(0xFFE5E0D6); // Borde sutil y limpio

  // Marcas, Énfasis y Primarios
  static const Color primaryNavy =
      Color(0xFF0D284E); // Azul noche institucional solemne
  static const Color goldAccent =
      Color(0xFFD49A3D); // Dorado suave / unción celestial
  static const Color liveRed = Color(0xFFDC2626); // Rojo vivo para tag EN VIVO
  static const Color liveBadgeBg =
      Color(0xFFEF4444); // Rojo de fondo de transmisión
  static const Color audioButtonBg =
      Color(0xFFDED8CD); // Fondo botón de modo audio
  static const Color celestialBlueIcon = Color.fromARGB(255, 130, 182, 255); 

  // WhatsApp
  static const Color whatsappGreen = Color(0xFF25D366); // Verde WhatsApp
  static const Color whatsappBg = Color(0xFFE8F5EE); // Verde suave de fondo

  // Redes Sociales (Iconos oficiales)
  static const Color facebookBlue = Color(0xFF1877F2);
  static const Color instagramPink = Color(0xFFE4405F);
  static const Color youtubeRed = Color(0xFFFF0000);
  static const Color tiktokBlack = Color(0xFF111827);

  // Tipografía y Textos
  static const Color textPrimary =
      Color(0xFF1A263D); // Tinta azul oscuro legible
  static const Color textSecondary = Color(0xFF64748B); // Gris pizarra suave
  static const Color textMuted =
      Color(0xFF94A3B8); // Gris atenuado para leyendas
}

class AppColorsDark {
  // Fondos y Superficies
  static const Color background =
      Color(0xFF090D16); // Fondo oscuro noche profunda
  static const Color surfaceCard =
      Color(0xFF131926); // Superficie de tarjetas / contenedores
  static const Color surfaceCardLight =
      Color(0xFF1B2334); // Variante interactiva para tarjetas
  static const Color borderSubtle = Color(0xFF222C40);
  static const Color primaryNavy =
      Color(0xFF0D284E); // Azul noche institucional solemne
  // Bordes sutiles para delimitar

  // Acentos y Marcas
  static const Color goldAccent =
      Color(0xFFFBBF24); // Dorado ámbar / unción celestial
  static const Color liveRed =
      Color(0xFFEF4444); // Rojo vibrante para etiqueta EN VIVO
  static const Color whatsappGreen =
      Color(0xFF22C55E); // Verde oficial WhatsApp
  static const Color whatsappBg =
      Color(0xFF0F241E); // Fondo verde nocturno suave

  // Redes Sociales
  static const Color facebookBlue = Color(0xFF1877F2);
  static const Color instagramPink = Color(0xFFE4405F);
  static const Color youtubeRed = Color(0xFFFF0000);
  static const Color tiktokWhite = Color(0xFFFFFFFF);

  // Tipografía
  static const Color textPrimary =
      Color(0xFFF8FAFC); // Blanco níveo de alto contraste
  static const Color textSecondary = Color(0xFF94A3B8); // Gris pizarra suave
  static const Color textMuted =
      Color(0xFF64748B); // Gris atenuado para leyendas
}
