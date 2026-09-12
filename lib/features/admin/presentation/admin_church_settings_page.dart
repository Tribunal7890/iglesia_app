import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../application/auth_providers.dart';
import '../../church/application/church_settings_providers.dart';
import '../../church/domain/church_settings.dart';

/// Pantalla `AdminChurchSettingsPage`: formulario para editar
/// `settings/church`. Solo alcanzable desde el panel administrativo
/// (la ruta ya esta protegida por `AdminPanelPage`, que solo se llega
/// si `adminAuthStateProvider` es `AdminAuthorized`).
class AdminChurchSettingsPage extends ConsumerStatefulWidget {
  const AdminChurchSettingsPage({super.key});

  @override
  ConsumerState<AdminChurchSettingsPage> createState() =>
      _AdminChurchSettingsPageState();
}

class _AdminChurchSettingsPageState extends ConsumerState<AdminChurchSettingsPage> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _churchName;
  late final TextEditingController _description;
  late final TextEditingController _logoUrl;
  late final TextEditingController _bannerUrl;
  late final TextEditingController _phone;
  late final TextEditingController _whatsapp;
  late final TextEditingController _email;
  late final TextEditingController _address;
  late final TextEditingController _website;

  bool _loadedInitialValues = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _churchName = TextEditingController();
    _description = TextEditingController();
    _logoUrl = TextEditingController();
    _bannerUrl = TextEditingController();
    _phone = TextEditingController();
    _whatsapp = TextEditingController();
    _email = TextEditingController();
    _address = TextEditingController();
    _website = TextEditingController();
  }

  @override
  void dispose() {
    _churchName.dispose();
    _description.dispose();
    _logoUrl.dispose();
    _bannerUrl.dispose();
    _phone.dispose();
    _whatsapp.dispose();
    _email.dispose();
    _address.dispose();
    _website.dispose();
    super.dispose();
  }

  void _fillFrom(ChurchSettings settings) {
    _churchName.text = settings.churchName;
    _description.text = settings.description;
    _logoUrl.text = settings.logoUrl;
    _bannerUrl.text = settings.bannerUrl;
    _phone.text = settings.phone;
    _whatsapp.text = settings.whatsapp;
    _email.text = settings.email;
    _address.text = settings.address;
    _website.text = settings.website;
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final uid = ref.read(firebaseAuthProvider).currentUser?.uid;
    if (uid == null) return; // no deberia pasar: esta pantalla exige admin

    setState(() => _saving = true);

    final settings = ChurchSettings(
      churchName: _churchName.text.trim(),
      description: _description.text.trim(),
      logoUrl: _logoUrl.text.trim(),
      bannerUrl: _bannerUrl.text.trim(),
      phone: _phone.text.trim(),
      whatsapp: _whatsapp.text.trim(),
      email: _email.text.trim(),
      address: _address.text.trim(),
      website: _website.text.trim(),
    );

    try {
      await ref
          .read(churchSettingsRepositoryProvider)
          .saveChurchSettings(settings, uid);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Información de la iglesia guardada.')),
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
    final settingsAsync = ref.watch(churchSettingsProvider);

    // Carga los valores actuales en los controllers una sola vez,
    // cuando llegan por primera vez (para no pisar lo que el admin ya
    // esta escribiendo si Firestore emite de nuevo mientras edita).
    settingsAsync.whenData((settings) {
      if (!_loadedInitialValues && settings != null) {
        _loadedInitialValues = true;
        _fillFrom(settings);
      }
    });

    return Scaffold(
      appBar: AppBar(title: const Text('Iglesia')),
      body: SafeArea(
        child: settingsAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => Center(child: Text('Error: $error')),
          data: (_) => Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _Field(controller: _churchName, label: 'Nombre de la iglesia', required: true),
                _Field(controller: _description, label: 'Descripción', maxLines: 3),
                _Field(controller: _logoUrl, label: 'URL del logo', keyboardType: TextInputType.url),
                _Field(controller: _bannerUrl, label: 'URL del banner', keyboardType: TextInputType.url),
                _Field(controller: _phone, label: 'Teléfono', keyboardType: TextInputType.phone),
                _Field(controller: _whatsapp, label: 'WhatsApp', keyboardType: TextInputType.phone),
                _Field(controller: _email, label: 'Email', keyboardType: TextInputType.emailAddress),
                _Field(controller: _address, label: 'Dirección'),
                _Field(controller: _website, label: 'Sitio web', keyboardType: TextInputType.url),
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
