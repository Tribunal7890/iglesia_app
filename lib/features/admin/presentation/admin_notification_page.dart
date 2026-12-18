import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../application/notification_providers.dart';

/// Pantalla `AdminNotificationPage`: enviar una notificación manual a
/// todos los usuarios, totalmente independiente del Live (funciona
/// aunque no exista, esté desactivado, o ya haya terminado).
class AdminNotificationPage extends ConsumerStatefulWidget {
  const AdminNotificationPage({super.key});

  @override
  ConsumerState<AdminNotificationPage> createState() =>
      _AdminNotificationPageState();
}

class _AdminNotificationPageState extends ConsumerState<AdminNotificationPage> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _message = TextEditingController();

  bool _sending = false;

  @override
  void dispose() {
    _title.dispose();
    _message.dispose();
    super.dispose();
  }

  Future<void> _confirmAndSend() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Enviar notificación'),
        content: const Text(
          '¿Deseas enviar esta notificación a todos los usuarios?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Enviar'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() => _sending = true);

    try {
      await ref.read(notificationServiceProvider).sendManualNotification(
            title: _title.text.trim(),
            message: _message.text.trim(),
          );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Notificación enviada correctamente.')),
        );
        _title.clear();
        _message.clear();
      }
    } on FirebaseFunctionsException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_messageForFunctionsError(e)),
            duration: const Duration(seconds: 6),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('No se pudo enviar la notificación: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  /// `not-found` es exactamente lo que devuelve Cloud Functions cuando
  /// la funcion invocada no existe como funcion DESPLEGADA (no un
  /// problema de nombre, region o autenticacion) -- el caso mas comun
  /// para este proyecto es que `firebase deploy --only functions`
  /// nunca se completo (requiere el plan Blaze). Se explica el motivo
  /// real en vez de mostrar solo el codigo de error crudo.
  String _messageForFunctionsError(FirebaseFunctionsException e) {
    if (e.code == 'not-found' || e.code == 'unavailable') {
      return 'Esta función todavía no está desplegada en Firebase '
          '(necesita el plan Blaze). Mientras tanto, podés enviar '
          'notificaciones manualmente desde Firebase Console → Cloud '
          'Messaging → "Redactar notificación", al topic '
          '"live_notifications".';
    }
    if (e.code == 'permission-denied') {
      return 'Tu cuenta no tiene permisos de administrador para enviar '
          'notificaciones.';
    }
    return e.message ?? 'No se pudo enviar la notificación.';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Notificaciones')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                child: const Padding(
                  padding: EdgeInsets.all(12),
                  child: Row(
                    children: [
                      Icon(Icons.info_outline, size: 20),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'El envío requiere que las Cloud Functions estén '
                          'desplegadas (plan Blaze). Si no lo están, vas a '
                          'ver un aviso explicándolo al intentar enviar.',
                          style: TextStyle(fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _title,
                decoration: const InputDecoration(
                  labelText: 'Título',
                  border: OutlineInputBorder(),
                ),
                validator: (value) =>
                    (value == null || value.trim().isEmpty) ? 'Campo obligatorio' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _message,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Mensaje',
                  border: OutlineInputBorder(),
                ),
                validator: (value) =>
                    (value == null || value.trim().isEmpty) ? 'Campo obligatorio' : null,
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: _sending ? null : _confirmAndSend,
                icon: _sending
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.send_outlined),
                label: Text(_sending ? 'Enviando...' : 'Enviar notificación'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
