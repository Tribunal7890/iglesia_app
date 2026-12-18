import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../application/stream_mode_notifier.dart';
import '../domain/stream_mode.dart';

/// Selector [ RADIO ] [ TV ] con el contenido del modo elegido debajo
/// (`child`: el reproductor de radio, o el Live de YouTube).
class StreamSection extends ConsumerWidget {
  const StreamSection({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(streamModeProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: SegmentedButton<StreamMode>(
            segments: const [
              ButtonSegment(
                value: StreamMode.radio,
                icon: Icon(Icons.radio),
                label: Text('RADIO'),
              ),
              ButtonSegment(
                value: StreamMode.tv,
                icon: Icon(Icons.live_tv),
                label: Text('TV'),
              ),
            ],
            selected: {mode},
            showSelectedIcon: false,
            onSelectionChanged: (selection) {
              ref.read(streamModeProvider.notifier).select(selection.first);
            },
          ),
        ),
        const SizedBox(height: 12),
        child,
      ],
    );
  }
}
