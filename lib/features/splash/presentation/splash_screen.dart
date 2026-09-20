import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/widgets/church_logo_avatar.dart';
import '../../church/application/church_settings_providers.dart';

/// Splash screen: logo + nombre de la iglesia + loader horizontal,
/// con una animacion suave de aparicion, y navegacion automatica al
/// Home al terminar.
///
/// Nombre y logo se leen de `settings/church` en Firestore (igual que
/// en `ChurchAppBar`), con reserva a `AppConstants.churchName` y el
/// icono de respaldo mientras carga o si el documento no existe.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fade;

  static const _splashDuration = Duration(milliseconds: 3600);

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..forward();
    _fade = CurvedAnimation(parent: _controller, curve: Curves.easeOut);

    Future.delayed(_splashDuration, () {
      if (mounted) context.go(AppRoutes.home);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final settings = ref.watch(churchSettingsProvider).valueOrNull;

    final name = settings?.churchName.isNotEmpty == true
        ? settings!.churchName
        : AppConstants.churchName;
    final logoUrl = settings?.logoUrl ?? '';

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      body: SafeArea(
        child: Center(
          child: FadeTransition(
            opacity: _fade,
            child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Spacer(flex: 2),
                Container(
                  width: 210,
                  height: 210,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: theme.colorScheme.secondary.withOpacity(0.18),
                        blurRadius: 36,
                        spreadRadius: 8,
                      ),
                      BoxShadow(
                        color: theme.colorScheme.primary.withOpacity(0.10),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: ClipOval(
                    child: ChurchLogoAvatar(logoUrl: logoUrl, radius: 56),
                  ),
                ),
                const SizedBox(height: 28),
                Text(
                  name.toUpperCase(),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  AppConstants.churchSlogan.toUpperCase(),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    letterSpacing: 2.4,
                    color: theme.colorScheme.secondary,
                  ),
                ),

                const Spacer(flex: 1),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(width: 32, height: 1, color: theme.colorScheme.secondary.withOpacity(0.4)),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: Icon(Icons.auto_awesome, size: 14, color: theme.colorScheme.secondary),
                    ),
                    Container(width: 32, height: 1, color: theme.colorScheme.secondary.withOpacity(0.4)),
                  ],
                ),
                const SizedBox(height: 16),

                // Cita Bíblica
                Text(
                  AppConstants.welcomeMessageSplash,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontStyle: FontStyle.italic,
                    height: 1.5,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  AppConstants.subtitleMessageSplash,
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    letterSpacing: 2.0,
                    color: theme.colorScheme.secondary,
                  ),
                ),

                const Spacer(flex: 2),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildDot(theme.colorScheme.secondary),
                    const SizedBox(width: 8),
                    _buildDot(theme.colorScheme.tertiary),
                    const SizedBox(width: 8),
                    _buildDot(theme.colorScheme.primary),
                  ],
                ),
                const SizedBox(height: 32),
                SizedBox(
                  width: 160,
                  child: LinearProgressIndicator(
                    borderRadius: BorderRadius.circular(8),
                    color: theme.colorScheme.secondary,
                  ),
                ),
                const SizedBox(height: 14),

                Text(
                  'CARGANDO ...',
                  style: theme.textTheme.bodySmall?.copyWith(
                    letterSpacing: 2.2,
                    fontWeight: FontWeight.w600,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
      ),
    );
  }

  Widget _buildDot(Color color) {
    return Container(
      width: 7,
      height: 7,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
    );
  }
}
