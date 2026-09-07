import 'package:flutter/widgets.dart';

/// Tamanos de pantalla que la app reconoce.
///
/// Se basa en el ANCHO disponible (no en el dispositivo fisico),
/// asi que tambien funciona correctamente en orientacion horizontal
/// y en modo split-screen.
enum ScreenSize { smallPhone, largePhone, tablet }

/// Breakpoints simples, pensados para este proyecto.
/// No se usa ningun paquete externo de grid: son solo umbrales de ancho.
class AppBreakpoints {
  AppBreakpoints._();

  /// Por debajo de este ancho: telefono pequeno / gama baja.
  static const double smallPhone = 360;

  /// Por debajo de este ancho: telefono grande. Por encima: tablet.
  static const double tablet = 600;

  static ScreenSize screenSizeOf(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width < smallPhone) return ScreenSize.smallPhone;
    if (width < tablet) return ScreenSize.largePhone;
    return ScreenSize.tablet;
  }

  static bool isTablet(BuildContext context) =>
      screenSizeOf(context) == ScreenSize.tablet;

  static bool isSmallPhone(BuildContext context) =>
      screenSizeOf(context) == ScreenSize.smallPhone;
}

/// Widget de utilidad para construir layouts distintos segun el ancho
/// disponible, sin repetir logica de MediaQuery en cada pantalla.
///
/// Uso:
/// ```dart
/// ResponsiveBuilder(
///   builder: (context, screenSize) {
///     if (screenSize == ScreenSize.tablet) return _TabletLayout();
///     return _PhoneLayout();
///   },
/// )
/// ```
class ResponsiveBuilder extends StatelessWidget {
  const ResponsiveBuilder({super.key, required this.builder});

  final Widget Function(BuildContext context, ScreenSize screenSize) builder;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final ScreenSize size;
        if (width < AppBreakpoints.smallPhone) {
          size = ScreenSize.smallPhone;
        } else if (width < AppBreakpoints.tablet) {
          size = ScreenSize.largePhone;
        } else {
          size = ScreenSize.tablet;
        }
        return builder(context, size);
      },
    );
  }
}

/// Devuelve un valor distinto segun el tamano de pantalla actual.
/// Util para paddings, tamanos de fuente, cantidad de columnas, etc.
T responsiveValue<T>(
  BuildContext context, {
  required T phone,
  T? largePhone,
  required T tablet,
}) {
  final size = AppBreakpoints.screenSizeOf(context);
  switch (size) {
    case ScreenSize.smallPhone:
      return phone;
    case ScreenSize.largePhone:
      return largePhone ?? phone;
    case ScreenSize.tablet:
      return tablet;
  }
}
