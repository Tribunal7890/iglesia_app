import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iglesia_app/features/church/application/church_settings_providers.dart';

import '../../../../core/responsive/breakpoints.dart';
import '../../../live/domain/live_state.dart';

/// Placeholder para cuando no hay reproductor que mostrar (cargando, sin
/// transmision, o error). El caso `LiveActive` no pasa por aca: lo
/// maneja directamente `HomeScreen`, porque necesita envolver TODA la
/// pestaña de Home en `YoutubePlayerBuilder` para que la pantalla
/// completa funcione correctamente (ver comentario en home_screen.dart).
class LiveStatusPlaceholder extends StatelessWidget {
  const LiveStatusPlaceholder({super.key, required this.state});

  final LiveState state;

  @override
  Widget build(BuildContext context) {
    final (icon, text) = switch (state) {
      LiveLoading() => (null, null),
      LiveError(:final message) => (
          Icons.error_outline,
          'Ocurrio un problema al cargar la transmision.\n$message',
        ),
      LiveInactive() => (
          Icons.live_tv_outlined,
          'Actualmente no hay una transmision en vivo.',
        ),
      LiveActive() => (null, null), // no deberia llegar aca
    };

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: icon == null
            ? const CircularProgressIndicator()
            : _StatusMessage(icon: icon, text: text!),
      ),
    );
  }
}

class _StatusMessage extends StatelessWidget {
  const _StatusMessage({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final iconSize = responsiveValue<double>(context, phone: 40, tablet: 56);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: iconSize, color: Theme.of(context).colorScheme.outline),
        const SizedBox(height: 12),
        Text(
          text,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      ],
    );
  }
}
