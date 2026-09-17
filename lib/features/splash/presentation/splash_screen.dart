import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iglesia_app/core/theme/app_theme.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/widgets/church_logo_avatar.dart';
import '../../church/application/church_settings_providers.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _mainController;
  late final AnimationController _dotsController;

  late final Animation<double> _fadeIn;
  late final Animation<double> _scale;
  late final Animation<double> _fadeOut;

  Timer? _navigationTimer;

  static const _splashDuration = Duration(milliseconds: 3200);

  @override
  void initState() {
    super.initState();

    // Animación principal del logo y textos.
    _mainController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3200),
    )..forward();

    // Aparición inicial.
    _fadeIn = CurvedAnimation(
      parent: _mainController,
      curve: const Interval(
        0.0,
        0.35,
        curve: Curves.easeOut,
      ),
    );

    // Pequeño zoom del logo.
    _scale = Tween<double>(
      begin: 0.82,
      end: 1.0,
    ).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(
          0.0,
          0.45,
          curve: Curves.easeOutBack,
        ),
      ),
    );

    // Desaparición al final.
    _fadeOut = Tween<double>(
      begin: 1.0,
      end: 0.0,
    ).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(
          0.78,
          1.0,
          curve: Curves.easeIn,
        ),
      ),
    );

    // Animación de los tres puntos.
    _dotsController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat();

    // Entrar al Home.
    _navigationTimer = Timer(_splashDuration, () {
      if (mounted) {
        context.go(AppRoutes.home);
      }
    });
  }

  @override
  void dispose() {
    _navigationTimer?.cancel();
    _mainController.dispose();
    _dotsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(churchSettingsProvider).valueOrNull;

    final churchName = settings?.churchName.isNotEmpty == true
        ? settings!.churchName
        : AppConstants.churchName;

    final logoUrl = settings?.logoUrl ?? '';

    return Scaffold(
      backgroundColor: AppColors.primaryBlue,
      body: AnimatedBuilder(
        animation: _mainController,
        builder: (context, child) {
          return Opacity(
            opacity: _fadeOut.value,
            child: child,
          );
        },
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: FadeTransition(
              opacity: _fadeIn,
              child: ScaleTransition(
                scale: _scale,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.fireGold.withOpacity(0.40),
                            blurRadius: 50,
                            spreadRadius: 2,
                            offset: const Offset(0, 12),
                          ),
                        ],
                      ),
                      child: ChurchLogoAvatar(
                        logoUrl: logoUrl,
                        radius: 72,
                      ),
                    ),

                    const SizedBox(height: 30),

                    SizedBox(
                      width: 280,
                      child: Text(
                        churchName.toUpperCase(),
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.bgSurface,
                          fontSize: 23,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.8,
                          height: 1.3,
                        ),
                      ),
                    ),

                    const SizedBox(height: 14),

                    const Text(
                      AppConstants.welcomeMessageSplash,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 17,
                        fontStyle: FontStyle.italic,
                        height: 1.5,
                        letterSpacing: 0.2,
                      ),
                    ),

                    const SizedBox(height: 30),

                    const Text(
                      AppConstants.loadingMessage,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppColors.fireGold,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.8,
                      ),
                    ),

                    const SizedBox(height: 30),

                    _LoadingDots(
                      controller: _dotsController,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LoadingDots extends StatelessWidget {
  final AnimationController controller;

  const _LoadingDots({
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, child) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(
            3,
            (index) {
              final start = index * 0.2;
              final end = start + 0.5;

              final progress = Curves.easeInOut.transform(
                ((controller.value - start) / (end - start))
                    .clamp(0.0, 1.0),
              );

              final scale = 0.75 + (progress * 0.35);
              final opacity = 0.35 + (progress * 0.65);

              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 5),
                child: Transform.scale(
                  scale: scale,
                  child: Opacity(
                    opacity: opacity,
                    child: Container(
                      width: 9,
                      height: 9,
                      decoration: const BoxDecoration(
                        color: Color(0xFFD97706),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
