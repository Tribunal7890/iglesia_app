import 'package:flutter/material.dart';

import '../../../../core/responsive/breakpoints.dart';
import '../../../live/domain/live_state.dart';

/// Placeholder para cuando no hay reproductor que mostrar.
///
/// - `LiveLoading`: muestra indicador de carga.
/// - `LiveInactive`: muestra un banner informativo indicando que
///   actualmente no hay transmisión.
/// - `LiveError`: muestra el mensaje de error.
/// - `LiveActive`: no debería llegar a este widget.
class LiveStatusPlaceholder extends StatelessWidget {
  const LiveStatusPlaceholder({
    super.key,
    required this.state,
  });

  final LiveState state;

  @override
  Widget build(BuildContext context) {
    return switch (state) {
      LiveLoading() => const _LoadingState(),
      LiveInactive() => const _InactiveBanner(),
      LiveError(:final message) => _ErrorState(message: message),
      LiveActive() => const SizedBox.shrink(),
    };
  }
}

class _LoadingState extends StatelessWidget {
  const _LoadingState();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(32),
      child: Center(
        child: CircularProgressIndicator(),
      ),
    );
  }
}

class _InactiveBanner extends StatelessWidget {
  const _InactiveBanner();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 16,
      ),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: colorScheme.outlineVariant,
        ),
      ),
      child: ResponsiveBuilder(
        builder: (context, screenSize) {
          final isTablet = screenSize == ScreenSize.tablet;

          return isTablet
              ? const Row(
                  children: [
                    _InactiveIcon(),
                    SizedBox(width: 20),
                    Expanded(
                      child: _InactiveContent(
                        crossAxisAlignment: CrossAxisAlignment.start,
                      ),
                    ),
                  ],
                )
              : const Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _InactiveIcon(),
                    SizedBox(height: 16),
                    _InactiveContent(
                      crossAxisAlignment: CrossAxisAlignment.center,
                    ),
                  ],
                );
        },
      ),
    );
  }
}

class _InactiveIcon extends StatelessWidget {
  const _InactiveIcon();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        color: colorScheme.onSurfaceVariant.withOpacity(0.12),
        shape: BoxShape.circle,
      ),
      child: Icon(
        Icons.live_tv_outlined,
        size: 28,
        color: colorScheme.onSurfaceVariant,
      ),
    );
  }
}

class _InactiveContent extends StatelessWidget {
  const _InactiveContent({
    required this.crossAxisAlignment,
  });

  final CrossAxisAlignment crossAxisAlignment;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: crossAxisAlignment,
      children: [
        Text(
          'No hay transmisión en vivo',
          textAlign: TextAlign.center,
          style: theme.textTheme.titleMedium?.copyWith(
            color: colorScheme.onSurface,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Actualmente no estamos transmitiendo. '
          'Cuando comience una transmisión, podrás verla aquí.',
          textAlign: crossAxisAlignment == CrossAxisAlignment.center
              ? TextAlign.center
              : TextAlign.start,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: colorScheme.onSurfaceVariant,
            height: 1.45,
          ),
        ),
      ],
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({
    required this.message,
  });

  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.error_outline_rounded,
              size: 48,
              color: colorScheme.error,
            ),
            const SizedBox(height: 12),
            Text(
              'No se pudo cargar la transmisión',
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              message,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
