import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../live/application/live_providers.dart';
import '../../live/domain/live_info.dart';

/// Pantalla de administración del YouTube Live: configurar manualmente
/// el video, activar/desactivar, decidir si notificar, y finalizar la
/// transmisión actual.
///
/// Escribe en el mismo `live/current` que ya usa el resto de la app
/// (ver comentario en `live_repository.dart`) -- no crea un documento
/// separado.
class AdminLiveSettingsPage extends ConsumerStatefulWidget {
  const AdminLiveSettingsPage({super.key});

  @override
  ConsumerState<AdminLiveSettingsPage> createState() =>
      _AdminLiveSettingsPageState();
}

class _AdminLiveSettingsPageState extends ConsumerState<AdminLiveSettingsPage> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _videoId;
  late final TextEditingController _title;
  late final TextEditingController _description;
  late final TextEditingController _thumbnailUrl;

  bool _isLive = false;
  bool _notifyUsers = false;
  DateTime? _scheduledAt;

  bool _loadedInitialValues = false;
  String _previousVideoId = '';
  bool _saving = false;
  bool _finalizing = false;

  @override
  void initState() {
    super.initState();
    _videoId = TextEditingController();
    _title = TextEditingController();
    _description = TextEditingController();
    _thumbnailUrl = TextEditingController();
  }

  @override
  void dispose() {
    _videoId.dispose();
    _title.dispose();
    _description.dispose();
    _thumbnailUrl.dispose();
    super.dispose();
  }

  void _fillFrom(LiveInfo info) {
    _videoId.text = info.videoId;
    _title.text = info.title;
    _description.text = info.description;
    _thumbnailUrl.text = info.thumbnail;
    _isLive = info.isLive;
    _notifyUsers = info.notifyUsers;
    _scheduledAt = info.scheduledAt;
    _previousVideoId = info.videoId;
  }

  Future<void> _pickScheduledAt() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: _scheduledAt ?? now,
      firstDate: now.subtract(const Duration(days: 1)),
      lastDate: now.add(const Duration(days: 365)),
    );
    if (date == null || !mounted) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_scheduledAt ?? now),
    );
    if (time == null) return;

    setState(() {
      _scheduledAt = DateTime(date.year, date.month, date.day, time.hour, time.minute);
    });
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _saving = true);

    final videoId = _videoId.text.trim();

    try {
      await ref.read(liveRepositoryProvider).saveLiveSettings(
            videoId: videoId,
            title: _title.text.trim(),
            description: _description.text.trim(),
            thumbnailUrl: _thumbnailUrl.text.trim(),
            isLive: _isLive,
            notifyUsers: _notifyUsers,
            scheduledAt: _scheduledAt,
            isNewVideo: videoId != _previousVideoId,
          );
      _previousVideoId = videoId;
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Configuración del Live guardada.')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('No se pudo guardar: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _confirmFinalize() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Finalizar transmisión'),
        content: const Text('¿Deseas finalizar la transmisión actual?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Finalizar'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    setState(() => _finalizing = true);
    try {
      await ref.read(liveRepositoryProvider).finalizeLive();
      setState(() => _isLive = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Transmisión finalizada.')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('No se pudo finalizar: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _finalizing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final liveAsync = ref.watch(liveInfoStreamProvider);

    liveAsync.whenData((info) {
      if (!_loadedInitialValues && info != null) {
        _loadedInitialValues = true;
        _fillFrom(info);
      }
      if (!_loadedInitialValues) {
        // No existe el documento todavia: se considera "cargado" con
        // valores vacios, para no bloquear el formulario para siempre.
        _loadedInitialValues = true;
      }
    });

    return Scaffold(
      appBar: AppBar(title: const Text('YouTube Live')),
      body: SafeArea(
        child: liveAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => Center(child: Text('Error: $error')),
          data: (_) => Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.circle,
                      size: 12,
                      color: _isLive
                          ? Theme.of(context).colorScheme.error
                          : Theme.of(context).colorScheme.outline,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _isLive ? 'EN VIVO' : 'Sin transmisión activa',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _Field(controller: _videoId, label: 'Video ID', required: true),
                _Field(controller: _title, label: 'Título'),
                _Field(controller: _description, label: 'Descripción', maxLines: 3),
                _Field(
                  controller: _thumbnailUrl,
                  label: 'Thumbnail (opcional)',
                  keyboardType: TextInputType.url,
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Fecha/hora programada (opcional)'),
                  subtitle: Text(
                    _scheduledAt != null
                        ? _scheduledAt.toString()
                        : 'No configurada',
                  ),
                  trailing: const Icon(Icons.edit_calendar_outlined),
                  onTap: _pickScheduledAt,
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Activar Live'),
                  value: _isLive,
                  onChanged: (value) => setState(() => _isLive = value),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Notificar usuarios al guardar'),
                  subtitle: const Text(
                    'El envío real depende de que las Cloud Functions estén desplegadas (plan Blaze) — ver README.',
                  ),
                  value: _notifyUsers,
                  onChanged: (value) => setState(() => _notifyUsers = value),
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: _saving ? null : _save,
                  icon: _saving
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.save_outlined),
                  label: Text(_saving ? 'Guardando...' : 'Guardar'),
                ),
                if (_isLive) ...[
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: _finalizing ? null : _confirmFinalize,
                    icon: _finalizing
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.stop_circle_outlined),
                    label: Text(_finalizing ? 'Finalizando...' : 'Finalizar transmisión'),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Field extends StatelessWidget {
  const _Field({
    required this.controller,
    required this.label,
    this.required = false,
    this.maxLines = 1,
    this.keyboardType,
  });

  final TextEditingController controller;
  final String label;
  final bool required;
  final int maxLines;
  final TextInputType? keyboardType;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: required ? '$label *' : label,
          border: const OutlineInputBorder(),
        ),
        validator: required
            ? (value) =>
                (value == null || value.trim().isEmpty) ? 'Campo obligatorio' : null
            : null,
      ),
    );
  }
}
