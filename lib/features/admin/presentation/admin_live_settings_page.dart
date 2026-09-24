import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../live/application/live_providers.dart';
import '../../live/domain/live_info.dart';

/// Pantalla de administración de YouTube Live.
///
/// Permite:
/// - Configurar el video, título, descripción y miniatura.
/// - Activar o desactivar la transmisión.
/// - Configurar notificaciones.
/// - Programar fecha y hora.
/// - Guardar la configuración en live/current.
/// - Finalizar la transmisión actual.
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

  // ---------------------------------------------------------------------------
  // CARGA DE DATOS
  // ---------------------------------------------------------------------------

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

  // ---------------------------------------------------------------------------
  // FECHA Y HORA
  // ---------------------------------------------------------------------------

  Future<void> _pickScheduledAt() async {
    final now = DateTime.now();

    final date = await showDatePicker(
      context: context,
      initialDate: _scheduledAt ?? now,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: now.add(const Duration(days: 365)),
      helpText: 'Selecciona la fecha',
      cancelText: 'Cancelar',
      confirmText: 'Aceptar',
    );

    if (date == null || !mounted) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_scheduledAt ?? now),
      helpText: 'Selecciona la hora',
      cancelText: 'Cancelar',
      confirmText: 'Aceptar',
    );

    if (time == null || !mounted) return;

    setState(() {
      _scheduledAt = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );
    });
  }

  void _clearScheduledAt() {
    setState(() {
      _scheduledAt = null;
    });
  }

  String _formatScheduledDate(DateTime date) {
    const months = [
      'enero',
      'febrero',
      'marzo',
      'abril',
      'mayo',
      'junio',
      'julio',
      'agosto',
      'septiembre',
      'octubre',
      'noviembre',
      'diciembre',
    ];

    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');

    return '${date.day} de ${months[date.month - 1]} '
        'de ${date.year}, $hour:$minute';
  }

  // ---------------------------------------------------------------------------
  // GUARDAR
  // ---------------------------------------------------------------------------

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    FocusScope.of(context).unfocus();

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
        _showSuccessSnackBar(
          'Configuración del Live guardada.',
        );
      }
    } catch (e) {
      if (mounted) {
        _showErrorSnackBar(
          'No se pudo guardar: $e',
        );
      }
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  // ---------------------------------------------------------------------------
  // FINALIZAR TRANSMISIÓN
  // ---------------------------------------------------------------------------

  Future<void> _confirmFinalize() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        final colors = Theme.of(dialogContext).colorScheme;

        return AlertDialog(
          icon: Icon(
            Icons.stop_circle_outlined,
            color: colors.error,
            size: 36,
          ),
          title: const Text('Finalizar transmisión'),
          content: const Text(
            '¿Deseas finalizar la transmisión actual? '
            'Esta acción desactivará el estado del Live.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: colors.error,
                foregroundColor: colors.onError,
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Finalizar'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    setState(() => _finalizing = true);

    try {
      await ref.read(liveRepositoryProvider).finalizeLive();

      if (mounted) {
        setState(() => _isLive = false);

        _showSuccessSnackBar(
          'Transmisión finalizada.',
        );
      }
    } catch (e) {
      if (mounted) {
        _showErrorSnackBar(
          'No se pudo finalizar: $e',
        );
      }
    } finally {
      if (mounted) {
        setState(() => _finalizing = false);
      }
    }
  }

  // ---------------------------------------------------------------------------
  // MENSAJES
  // ---------------------------------------------------------------------------

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Row(
            children: [
              const Icon(
                Icons.check_circle_outline,
                color: Colors.white,
              ),
              const SizedBox(width: 12),
              Expanded(child: Text(message)),
            ],
          ),
        ),
      );
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: Theme.of(context).colorScheme.error,
          content: Row(
            children: [
              const Icon(
                Icons.error_outline,
                color: Colors.white,
              ),
              const SizedBox(width: 12),
              Expanded(child: Text(message)),
            ],
          ),
        ),
      );
  }

  // ---------------------------------------------------------------------------
  // COMPONENTES DE DISEÑO
  // ---------------------------------------------------------------------------

  Widget _sectionCard({
    required BuildContext context,
    required String title,
    required IconData icon,
    required List<Widget> children,
    String? subtitle,
  }) {
    final colors = Theme.of(context).colorScheme;

    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(
          color: colors.outlineVariant,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: colors.secondaryContainer,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    icon,
                    color: colors.onSecondaryContainer,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style:
                            Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                      ),
                      if (subtitle != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          subtitle,
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: colors.onSurfaceVariant,
                                  ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildStatusCard(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    final statusColor = _isLive ? colors.error : colors.onSurfaceVariant;

    final statusBackground =
        _isLive ? colors.errorContainer : colors.surfaceContainerHighest;

    final statusTextColor =
        _isLive ? colors.onErrorContainer : colors.onSurfaceVariant;

    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: statusBackground,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: statusTextColor,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  _isLive ? 'EN VIVO' : 'SIN TRANSMISIÓN ACTIVA',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: statusTextColor,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.5,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Text(
                    _isLive
                        ? 'Tu transmisión está activa'
                        : 'Tu Live está desactivado',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: statusTextColor,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ),
                Icon(
                  _isLive ? Icons.live_tv_rounded : Icons.tv_off_rounded,
                  size: 42,
                  color: statusTextColor,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              _isLive
                  ? 'Los usuarios pueden ver el estado activo del Live.'
                  : 'Activa el Live para mostrar la transmisión como disponible.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: statusTextColor,
                  ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSwitchTile({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(18),
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 8,
      ),
      child: Row(
        children: [
          Icon(
            icon,
            color: colors.onSurfaceVariant,
            size: 23,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Switch.adaptive(
            value: value,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }

  Widget _buildScheduleTile(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(18),
      ),
      padding: const EdgeInsets.all(14),
      child: Column(
        children: [
          Row(
            children: [
              Icon(
                Icons.calendar_month_outlined,
                color: colors.onSurfaceVariant,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Fecha y hora programada',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _scheduledAt != null
                          ? _formatScheduledDate(_scheduledAt!)
                          : 'No configurada',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Editar fecha y hora',
                onPressed: _pickScheduledAt,
                icon: const Icon(Icons.edit_calendar_outlined),
              ),
            ],
          ),
          if (_scheduledAt != null) ...[
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: _clearScheduledAt,
                icon: const Icon(Icons.clear, size: 18),
                label: const Text('Quitar programación'),
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // BUILD
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final liveAsync = ref.watch(liveInfoStreamProvider);

    liveAsync.whenData((info) {
      if (!_loadedInitialValues && info != null) {
        _loadedInitialValues = true;
        _fillFrom(info);
      }

      if (!_loadedInitialValues && info == null) {
        _loadedInitialValues = true;
      }
    });

    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'YouTube Live',
          style: TextStyle(
            fontWeight: FontWeight.w700,
          ),
        ),
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      body: SafeArea(
        child: liveAsync.when(
          loading: () => const Center(
            child: CircularProgressIndicator(),
          ),
          error: (error, _) => _buildErrorState(
            context,
            error,
          ),
          data: (_) => Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              children: [
                Text(
                  'Administración de transmisión',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 20),

                // Estado
                _buildStatusCard(context),

                const SizedBox(height: 20),

                // Información del video
                _sectionCard(
                  context: context,
                  title: 'Información del video',
                  subtitle: 'Configura los datos que se mostrarán del Live.',
                  icon: Icons.video_library_outlined,
                  children: [
                    _Field(
                      controller: _videoId,
                      label: 'Video ID',
                      hint: 'Ej. dQw4w9WgXcQ',
                      required: true,
                      prefixIcon: Icons.video_camera_back_outlined,
                    ),
                    const SizedBox(height: 16),
                    _Field(
                      controller: _title,
                      label: 'Título',
                      hint: 'Título de la transmisión',
                      prefixIcon: Icons.title_outlined,
                    ),
                    const SizedBox(height: 16),
                    _Field(
                      controller: _description,
                      label: 'Descripción',
                      hint: 'Escribe una descripción...',
                      maxLines: 4,
                      prefixIcon: Icons.description_outlined,
                      alignLabelWithHint: true,
                    ),
                    const SizedBox(height: 16),
                    _Field(
                      controller: _thumbnailUrl,
                      label: 'Thumbnail (opcional)',
                      hint: 'https://...',
                      keyboardType: TextInputType.url,
                      prefixIcon: Icons.image_outlined,
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                // Programación
                // _sectionCard(
                //   context: context,
                //   title: 'Programación',
                //   subtitle: 'Configura cuándo se realizará el Live.',
                //   icon: Icons.calendar_month_outlined,
                //   children: [
                //     _buildScheduleTile(context),
                //   ],
                // ),

                // const SizedBox(height: 20),

                // Configuración
                _sectionCard(
                  context: context,
                  title: 'Configuración',
                  subtitle: 'Controla el estado y las notificaciones.',
                  icon: Icons.tune_rounded,
                  children: [
                    _buildSwitchTile(
                      context: context,
                      icon: Icons.live_tv_outlined,
                      title: 'Activar Live',
                      subtitle: 'Muestra la transmisión como activa.',
                      value: _isLive,
                      onChanged: (value) {
                        setState(() => _isLive = value);
                      },
                    ),
                    const SizedBox(height: 12),
                    _buildSwitchTile(
                      context: context,
                      icon: Icons.notifications_active_outlined,
                      title: 'Notificar usuarios',
                      subtitle: 'Envía una notificación al guardar.',
                      value: _notifyUsers,
                      onChanged: (value) {
                        setState(() => _notifyUsers = value);
                      },
                    ),
                    const SizedBox(height: 12),
                    // Container(
                    //   padding: const EdgeInsets.all(12),
                    //   decoration: BoxDecoration(
                    //     color: colors.surfaceContainerHighest,
                    //     borderRadius: BorderRadius.circular(14),
                    //   ),
                    //   child: Row(
                    //     crossAxisAlignment: CrossAxisAlignment.start,
                    //     children: [
                    //       Icon(
                    //         Icons.info_outline,
                    //         color: colors.onSurfaceVariant,
                    //         size: 20,
                    //       ),
                    //       const SizedBox(width: 10),
                    //       Expanded(
                    //         child: Text(
                    //           'El envío real de notificaciones depende '
                    //           'de que las Cloud Functions estén '
                    //           'desplegadas y de la configuración del '
                    //           'proyecto (plan Blaze).',
                    //           style: theme.textTheme.bodySmall?.copyWith(
                    //             color: colors.onSurfaceVariant,
                    //           ),
                    //         ),
                    //       ),
                    //     ],
                    //   ),
                    // ),
                  ],
                ),

                const SizedBox(height: 28),

                // Botón guardar
                SizedBox(
                  height: 56,
                  child: FilledButton.icon(
                    onPressed: _saving ? null : _save,
                    icon: _saving
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                            ),
                          )
                        : const Icon(Icons.save_outlined),
                    label: Text(
                      _saving
                          ? 'Guardando configuración...'
                          : 'Guardar configuración',
                    ),
                  ),
                ),

                // Botón finalizar
                if (_isLive) ...[
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 52,
                    child: OutlinedButton.icon(
                      onPressed: _finalizing ? null : _confirmFinalize,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: colors.error,
                        side: BorderSide(
                          color: colors.error,
                        ),
                      ),
                      icon: _finalizing
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                              ),
                            )
                          : const Icon(
                              Icons.stop_circle_outlined,
                            ),
                      label: Text(
                        _finalizing
                            ? 'Finalizando...'
                            : 'Finalizar transmisión',
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildErrorState(
    BuildContext context,
    Object error,
  ) {
    final colors = Theme.of(context).colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.cloud_off_outlined,
              size: 56,
              color: colors.error,
            ),
            const SizedBox(height: 16),
            Text(
              'No se pudo cargar la configuración',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              '$error',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

// =============================================================================
// CAMPO REUTILIZABLE
// =============================================================================

class _Field extends StatelessWidget {
  const _Field({
    required this.controller,
    required this.label,
    this.hint,
    this.required = false,
    this.maxLines = 1,
    this.keyboardType,
    this.prefixIcon,
    this.alignLabelWithHint = false,
  });

  final TextEditingController controller;
  final String label;
  final String? hint;
  final bool required;
  final int maxLines;
  final TextInputType? keyboardType;
  final IconData? prefixIcon;
  final bool alignLabelWithHint;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      textCapitalization: TextCapitalization.sentences,
      decoration: InputDecoration(
        labelText: required ? '$label *' : label,
        hintText: hint,
        prefixIcon: prefixIcon != null ? Icon(prefixIcon) : null,
        alignLabelWithHint: alignLabelWithHint,

        filled: true,
        fillColor: colors.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(
            color: colors.outlineVariant,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(
            color: colors.outlineVariant,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(
            color: colors.primary,
            width: 2,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(
            color: colors.error,
          ),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(
            color: colors.error,
            width: 2,
          ),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
      ),
    );
  }
}
