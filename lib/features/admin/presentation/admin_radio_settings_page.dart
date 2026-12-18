import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../radio/application/radio_providers.dart';
import '../../radio/domain/radio_settings.dart';
import '../application/auth_providers.dart';

/// Pantalla de administracion de la radio: URLs del streaming, separadas
/// por comas, en orden de prioridad. Se guardan en `settings/radio` y la
/// app las usa en su proxima conexion (sin publicar una nueva version).
///
/// Solo se llega aqui a traves de `AdminGuard` (ver `app_router.dart`), y
/// las reglas de Firestore (`isAdmin()`) son las que realmente impiden
/// que otro usuario escriba.
class AdminRadioSettingsPage extends ConsumerStatefulWidget {
  const AdminRadioSettingsPage({super.key});

  @override
  ConsumerState<AdminRadioSettingsPage> createState() =>
      _AdminRadioSettingsPageState();
}

class _AdminRadioSettingsPageState
    extends ConsumerState<AdminRadioSettingsPage> {
  final _formKey = GlobalKey<FormState>();
  final _urls = TextEditingController();

  bool _loadedInitialValue = false;
  bool _saving = false;

  @override
  void dispose() {
    _urls.dispose();
    super.dispose();
  }

  String? _validate(String? value) {
    final parsed = parseRadioUrls(value ?? '');
    if (parsed.invalid.isNotEmpty) {
      return 'URL no válida: ${parsed.invalid.first}\n'
          'Usá http:// o https:// y separá con comas.';
    }
    if (parsed.valid.isEmpty) return 'Ingresá al menos una URL.';
    return null;
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final uid = ref.read(firebaseAuthProvider).currentUser?.uid;
    if (uid == null) return; // no deberia pasar: esta pantalla exige admin

    // Se guarda normalizado: sin espacios de mas ni URLs repetidas.
    final normalized = parseRadioUrls(_urls.text).valid.join(', ');

    setState(() => _saving = true);
    try {
      await ref
          .read(radioSettingsRepositoryProvider)
          .saveStreamUrls(normalized, uid);
      if (mounted) {
        _urls.text = normalized;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('URLs de la radio guardadas.')),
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

  @override
  Widget build(BuildContext context) {
    final settingsAsync = ref.watch(radioSettingsProvider);
    final theme = Theme.of(context);

    // Carga el valor actual una sola vez (para no pisar lo que el admin ya
    // esta escribiendo si Firestore vuelve a emitir). Si todavia no hay
    // documento, se muestra la URL de respaldo, que es la que la app usa.
    settingsAsync.whenData((settings) {
      if (!_loadedInitialValue) {
        _loadedInitialValue = true;
        final saved = settings?.streamUrls.trim() ?? '';
        _urls.text = saved.isNotEmpty ? saved : AppConstants.radioStreamUrl;
      }
    });

    final preview = parseRadioUrls(_urls.text);

    return Scaffold(
      appBar: AppBar(title: const Text('Radio')),
      body: SafeArea(
        child: settingsAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => Center(child: Text('Error: $error')),
          data: (_) => Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Card(
                  color: theme.colorScheme.surfaceContainerHighest,
                  child: const Padding(
                    padding: EdgeInsets.all(12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.info_outline, size: 20),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'La app prueba las URLs en este orden. Si una no '
                            'conecta o se corta, pasa sola a la siguiente; si '
                            'ninguna funciona, avisa al usuario y le deja '
                            'reintentar. Los cambios se aplican en la próxima '
                            'conexión de la radio (al abrir la app, al '
                            'reanudar o tras un corte); no interrumpen a quien '
                            'está escuchando.',
                            style: TextStyle(fontSize: 12),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _urls,
                  minLines: 3,
                  maxLines: 8,
                  keyboardType: TextInputType.multiline,
                  decoration: const InputDecoration(
                    labelText: 'URLs de streaming (separadas por comas) *',
                    hintText: 'https://servidor1.com/stream, '
                        'https://servidor2.com/stream',
                    border: OutlineInputBorder(),
                  ),
                  validator: _validate,
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 12),
                if (preview.valid.isNotEmpty) ...[
                  Text('Orden de prueba:', style: theme.textTheme.labelLarge),
                  const SizedBox(height: 4),
                  for (var i = 0; i < preview.valid.length; i++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 2),
                      child: Text(
                        '${i + 1}. ${preview.valid[i]}${i == 0 ? '  (principal)' : ''}',
                        style: theme.textTheme.bodySmall,
                      ),
                    ),
                ],
                if (preview.invalid.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    'No válidas (se descartarán): ${preview.invalid.join(', ')}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.error,
                    ),
                  ),
                ],
                const SizedBox(height: 8),
                Text(
                  'Una URL no puede contener comas, porque la coma separa una '
                  'de otra.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.outline,
                  ),
                ),
                const SizedBox(height: 24),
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
              ],
            ),
          ),
        ),
      ),
    );
  }
}
