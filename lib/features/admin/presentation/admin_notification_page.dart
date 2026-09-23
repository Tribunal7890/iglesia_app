
import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../application/notification_providers.dart';

/// Pantalla de administración de notificaciones.
///
/// Permite enviar una notificación manual a todos los usuarios,
/// independientemente del estado del YouTube Live.
class AdminNotificationPage extends ConsumerStatefulWidget {
  const AdminNotificationPage({super.key});

  @override
  ConsumerState<AdminNotificationPage> createState() =>
      _AdminNotificationPageState();
}

class _AdminNotificationPageState
    extends ConsumerState<AdminNotificationPage> {
  final _formKey = GlobalKey<FormState>();

  final _title = TextEditingController();
  final _message = TextEditingController();

  bool _sending = false;

  static const int _maxTitleLength = 100;
  static const int _maxMessageLength = 500;

  @override
  void initState() {
    super.initState();

    _title.addListener(_onTextChanged);
    _message.addListener(_onTextChanged);
  }

  void _onTextChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    _title.removeListener(_onTextChanged);
    _message.removeListener(_onTextChanged);

    _title.dispose();
    _message.dispose();

    super.dispose();
  }

  // ---------------------------------------------------------------------------
  // ENVÍO DE NOTIFICACIÓN
  // ---------------------------------------------------------------------------

  Future<void> _confirmAndSend() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    FocusScope.of(context).unfocus();

    final confirmed = await _showConfirmationDialog();

    if (confirmed != true || !mounted) return;

    setState(() => _sending = true);

    try {
      await ref
          .read(notificationServiceProvider)
          .sendManualNotification(
            title: _title.text.trim(),
            message: _message.text.trim(),
          );

      if (mounted) {
        _showSuccessSnackBar(
          'Notificación enviada correctamente.',
        );

        _title.clear();
        _message.clear();
      }
    } on FirebaseFunctionsException catch (e) {
      if (mounted) {
        _showErrorSnackBar(
          _messageForFunctionsError(e),
          duration: const Duration(seconds: 6),
        );
      }
    } catch (e) {
      if (mounted) {
        _showErrorSnackBar(
          'No se pudo enviar la notificación: $e',
        );
      }
    } finally {
      if (mounted) {
        setState(() => _sending = false);
      }
    }
  }

  // ---------------------------------------------------------------------------
  // DIÁLOGO DE CONFIRMACIÓN
  // ---------------------------------------------------------------------------

  Future<bool?> _showConfirmationDialog() {
    final colors = Theme.of(context).colorScheme;

    return showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          icon: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: colors.primaryContainer,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.notifications_active_outlined,
              color: colors.onPrimaryContainer,
              size: 30,
            ),
          ),
          title: const Text(
            'Confirmar notificación',
            textAlign: TextAlign.center,
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '¿Deseas enviar esta notificación a todos los usuarios?',
                style: Theme.of(dialogContext).textTheme.bodyMedium,
              ),
              const SizedBox(height: 20),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: colors.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'VISTA PREVIA',
                      style: Theme.of(dialogContext)
                          .textTheme
                          .labelSmall
                          ?.copyWith(
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1,
                            color: colors.onSurfaceVariant,
                          ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      _title.text.trim(),
                      style: Theme.of(dialogContext)
                          .textTheme
                          .titleSmall
                          ?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _message.text.trim(),
                      style: Theme.of(dialogContext)
                          .textTheme
                          .bodyMedium
                          ?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancelar'),
            ),
            FilledButton.icon(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              icon: const Icon(Icons.send_outlined, size: 18),
              label: const Text('Enviar'),
            ),
          ],
        );
      },
    );
  }

  // ---------------------------------------------------------------------------
  // ERRORES DE FIREBASE FUNCTIONS
  // ---------------------------------------------------------------------------

  String _messageForFunctionsError(
    FirebaseFunctionsException e,
  ) {
    if (e.code == 'not-found' || e.code == 'unavailable') {
      return 'Esta función todavía no está desplegada en Firebase '
          '(necesita el plan Blaze). Mientras tanto, podés enviar '
          'notificaciones manualmente desde Firebase Console → '
          'Cloud Messaging → "Redactar notificación", al topic '
          '"live_notifications".';
    }

    if (e.code == 'permission-denied') {
      return 'Tu cuenta no tiene permisos de administrador '
          'para enviar notificaciones.';
    }

    return e.message ?? 'No se pudo enviar la notificación.';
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

  void _showErrorSnackBar(
    String message, {
    Duration duration = const Duration(seconds: 5),
  }) {
    final colors = Theme.of(context).colorScheme;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: colors.error,
          duration: duration,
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
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      if (subtitle != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          subtitle,
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(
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

  Widget _buildHeaderCard(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: colors.primaryContainer,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: colors.primary,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(
                Icons.notifications_active_rounded,
                color: colors.onPrimary,
                size: 28,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Enviar notificación',
                    style: Theme.of(context)
                        .textTheme
                        .titleLarge
                        ?.copyWith(
                          color: colors.onPrimaryContainer,
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Comunícate con todos los usuarios '
                    'mediante un mensaje personalizado.',
                    style: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.copyWith(
                          color: colors.onPrimaryContainer,
                        ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.info_outline_rounded,
            color: colors.onSurfaceVariant,
            size: 22,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'El envío requiere que las Cloud Functions estén '
              'desplegadas (plan Blaze). Si no lo están, '
              'verás un aviso al intentar enviar.',
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(
                    color: colors.onSurfaceVariant,
                    height: 1.5,
                  ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required BuildContext context,
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    required int maxLength,
    required String? Function(String?) validator,
    int maxLines = 1,
    bool alignLabelWithHint = false,
  }) {
    final colors = Theme.of(context).colorScheme;

    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      maxLength: maxLength,
      textCapitalization: TextCapitalization.sentences,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon),
        filled: true,
        fillColor: colors.surfaceContainerLowest,
        counterText: '',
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
      alignLabelWithHint: alignLabelWithHint,
      ),
      validator: validator,
    );
  }

  Widget _buildCharacterCounter({
    required BuildContext context,
    required int current,
    required int max,
  }) {
    final colors = Theme.of(context).colorScheme;

    return Align(
      alignment: Alignment.centerRight,
      child: Text(
        '$current/$max',
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: current > max
                  ? colors.error
                  : colors.onSurfaceVariant,
              fontWeight: FontWeight.w500,
            ),
      ),
    );
  }

  Widget _buildSendingButton(BuildContext context) {
    return SizedBox(
      height: 56,
      width: double.infinity,
      child: FilledButton.icon(
        onPressed: _sending ? null : _confirmAndSend,
        icon: _sending
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                ),
              )
            : const Icon(Icons.send_rounded),
        label: Text(
          _sending ? 'Enviando notificación...' : 'Enviar notificación',
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // BUILD
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Notificaciones',
          style: TextStyle(
            fontWeight: FontWeight.w700,
          ),
        ),
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              Text(
                'Panel de administración',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 20),

              // Encabezado
              _buildHeaderCard(context),

              const SizedBox(height: 16),

              // Información
              _buildInfoCard(context),

              const SizedBox(height: 20),

              // Composición
              _sectionCard(
                context: context,
                title: 'Componer notificación',
                subtitle: 'Escribe el contenido que recibirán los usuarios.',
                icon: Icons.edit_note_rounded,
                children: [
                  _buildTextField(
                    context: context,
                    controller: _title,
                    label: 'Título',
                    hint: 'Ej. Nueva transmisión disponible',
                    icon: Icons.title_rounded,
                    maxLength: _maxTitleLength,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'El título es obligatorio';
                      }

                      if (value.trim().length > _maxTitleLength) {
                        return 'El título es demasiado largo';
                      }

                      return null;
                    },
                  ),
                  const SizedBox(height: 8),
                  _buildCharacterCounter(
                    context: context,
                    current: _title.text.length,
                    max: _maxTitleLength,
                  ),
                  const SizedBox(height: 20),
                  _buildTextField(
                    context: context,
                    controller: _message,
                    label: 'Mensaje',
                    hint: 'Escribe el mensaje para los usuarios...',
                    icon: Icons.message_outlined,
                    maxLength: _maxMessageLength,
                    maxLines: 5,
                    alignLabelWithHint: true,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'El mensaje es obligatorio';
                      }

                      if (value.trim().length > _maxMessageLength) {
                        return 'El mensaje es demasiado largo';
                      }

                      return null;
                    },
                  ),
                  const SizedBox(height: 8),
                  _buildCharacterCounter(
                    context: context,
                    current: _message.text.length,
                    max: _maxMessageLength,
                  ),
                ],
              ),

              const SizedBox(height: 28),

              // Acción
              _buildSendingButton(context),

              const SizedBox(height: 12),

              Center(
                child: Text(
                  'La notificación se enviará a todos los usuarios.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
