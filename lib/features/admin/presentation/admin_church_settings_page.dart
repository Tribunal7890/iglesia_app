import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../application/auth_providers.dart';
import '../../church/application/church_settings_providers.dart';
import '../../church/domain/church_settings.dart';

/// Pantalla para editar la información de la iglesia.
class AdminChurchSettingsPage extends ConsumerStatefulWidget {
  const AdminChurchSettingsPage({super.key});

  @override
  ConsumerState<AdminChurchSettingsPage> createState() =>
      _AdminChurchSettingsPageState();
}

class _AdminChurchSettingsPageState
    extends ConsumerState<AdminChurchSettingsPage> {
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

    _logoUrl.addListener(_onImageUrlChanged);
    _bannerUrl.addListener(_onImageUrlChanged);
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

  void _onImageUrlChanged() {
    if (mounted) setState(() {});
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
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final uid = ref.read(firebaseAuthProvider).currentUser?.uid;

    if (uid == null) return;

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
          const SnackBar(
            behavior: SnackBarBehavior.floating,
            content: Text(
              'Información de la iglesia guardada.',
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            content: Text('No se pudo guardar: $e'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final settingsAsync = ref.watch(churchSettingsProvider);

    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    settingsAsync.whenData((settings) {
      if (!_loadedInitialValues && settings != null) {
        _loadedInitialValues = true;
        _fillFrom(settings);
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Configuración de la iglesia',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: SafeArea(
        child: settingsAsync.when(
          loading: () => const Center(
            child: CircularProgressIndicator(),
          ),
          error: (error, _) => const _ErrorView(
            message: 'No se pudo cargar la configuración.',
          ),
          data: (_) => Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                20,
                20,
                20,
                32,
              ),
              children: [
                // Encabezado
                const _PageIntro(
                  icon: Icons.church_outlined,
                  title: 'Información de la iglesia',
                  description: 'Administra los datos que se mostrarán '
                      'en tu aplicación.',
                ),

                const SizedBox(height: 28),

                // Información general
                const _SectionTitle(
                  icon: Icons.info_outline,
                  title: 'Información general',
                  description: 'Nombre y descripción de la iglesia.',
                ),

                const SizedBox(height: 14),

                _Field(
                  controller: _churchName,
                  label: 'Nombre de la iglesia',
                  icon: Icons.church_outlined,
                  required: true,
                ),

                _Field(
                  controller: _description,
                  label: 'Descripción',
                  icon: Icons.description_outlined,
                  maxLines: 4,
                ),

                const SizedBox(height: 16),

                // Identidad visual
                const _SectionTitle(
                  icon: Icons.palette_outlined,
                  title: 'Identidad visual',
                  description: 'Personaliza el logo y banner de la iglesia.',
                ),

                const SizedBox(height: 14),

                _Field(
                  controller: _logoUrl,
                  label: 'URL del logo',
                  icon: Icons.image_outlined,
                  keyboardType: TextInputType.url,
                ),

                if (_logoUrl.text.trim().isNotEmpty) ...[
                  _ImagePreview(
                    title: 'Vista previa del logo',
                    imageUrl: _logoUrl.text.trim(),
                    aspectRatio: 1,
                  ),
                  const SizedBox(height: 16),
                ],

                _Field(
                  controller: _bannerUrl,
                  label: 'URL del banner',
                  icon: Icons.panorama_outlined,
                  keyboardType: TextInputType.url,
                ),

                if (_bannerUrl.text.trim().isNotEmpty) ...[
                  _ImagePreview(
                    title: 'Vista previa del banner',
                    imageUrl: _bannerUrl.text.trim(),
                    aspectRatio: 16 / 9,
                  ),
                  const SizedBox(height: 16),
                ],

                const SizedBox(height: 8),

                // Contacto
                const _SectionTitle(
                  icon: Icons.contact_phone_outlined,
                  title: 'Información de contacto',
                  description:
                      'Datos para que los miembros puedan comunicarse.',
                ),

                const SizedBox(height: 14),

                _Field(
                  controller: _phone,
                  label: 'Teléfono',
                  icon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                ),

                _Field(
                  controller: _whatsapp,
                  label: 'WhatsApp',
                  icon: Icons.chat_outlined,
                  keyboardType: TextInputType.phone,
                ),

                _Field(
                  controller: _email,
                  label: 'Correo electrónico',
                  icon: Icons.email_outlined,
                  keyboardType: TextInputType.emailAddress,
                  validator: _validateEmail,
                ),

                _Field(
                  controller: _address,
                  label: 'Dirección',
                  icon: Icons.location_on_outlined,
                  maxLines: 2,
                ),

                _Field(
                  controller: _website,
                  label: 'Sitio web',
                  icon: Icons.language_outlined,
                  keyboardType: TextInputType.url,
                  validator: _validateUrl,
                ),

                const SizedBox(height: 20),

                // Guardar
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: FilledButton.icon(
                    onPressed: _saving ? null : _save,
                    icon: _saving
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                            ),
                          )
                        : const Icon(Icons.save_outlined),
                    label: Text(
                      _saving ? 'Guardando...' : 'Guardar cambios',
                    ),
                    style: FilledButton.styleFrom(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                Center(
                  child: Text(
                    'Los cambios se guardarán en la configuración '
                    'de la iglesia.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String? _validateEmail(String? value) {
    final text = value?.trim() ?? '';

    if (text.isEmpty) return null;

    final emailRegex = RegExp(
      r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
    );

    if (!emailRegex.hasMatch(text)) {
      return 'Introduce un correo electrónico válido';
    }

    return null;
  }

  String? _validateUrl(String? value) {
    final text = value?.trim() ?? '';

    if (text.isEmpty) return null;

    final uri = Uri.tryParse(text);

    if (uri == null ||
        !uri.hasScheme ||
        !(uri.scheme == 'http' || uri.scheme == 'https') ||
        uri.host.isEmpty) {
      return 'Introduce una URL válida (https://...)';
    }

    return null;
  }
}

class _PageIntro extends StatelessWidget {
  const _PageIntro({
    required this.icon,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: theme.colorScheme.outlineVariant,
          width: 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: colorScheme.inversePrimary.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                icon,
                color: colorScheme.inversePrimary,
                size: 26,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    description,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                      height: 1.5,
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
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({
    required this.icon,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          size: 22,
          color: colorScheme.primary,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                description,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Field extends StatelessWidget {
  const _Field({
    required this.controller,
    required this.label,
    this.icon,
    this.required = false,
    this.maxLines = 1,
    this.keyboardType,
    this.validator,
  });

  final TextEditingController controller;
  final String label;
  final IconData? icon;
  final bool required;
  final int maxLines;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        keyboardType: keyboardType,
        validator: validator ??
            (required
                ? (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Campo obligatorio';
                    }
                    return null;
                  }
                : null),
        decoration: InputDecoration(
          labelText: required ? '$label *' : label,
          prefixIcon: icon == null ? null : Icon(icon),
          filled: true,
          fillColor: colorScheme.surface,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(
              color: colorScheme.outlineVariant,
            ),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(
              color: colorScheme.outlineVariant,
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(
              color: colorScheme.primary,
              width: 2,
            ),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(
              color: colorScheme.error,
            ),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(
              color: colorScheme.error,
              width: 2,
            ),
          ),
          alignLabelWithHint: maxLines > 1,
        ),
      ),
    );
  }
}

class _ImagePreview extends StatelessWidget {
  const _ImagePreview({
    required this.title,
    required this.imageUrl,
    required this.aspectRatio,
  });

  final String title;
  final String imageUrl;
  final double aspectRatio;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: theme.textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 10),
        AspectRatio(
          aspectRatio: aspectRatio,
          child: Container(
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: colorScheme.outlineVariant,
              ),
            ),
            child: Image.network(
              imageUrl,
              fit: BoxFit.cover,
              loadingBuilder: (context, child, progress) {
                if (progress == null) return child;

                return const Center(
                  child: CircularProgressIndicator(),
                );
              },
              errorBuilder: (context, error, stackTrace) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.broken_image_outlined,
                          size: 32,
                          color: colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'No se pudo cargar la imagen',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({
    required this.message,
  });

  final String message;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.error_outline_rounded,
              size: 40,
              color: colorScheme.error,
            ),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
