import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../social/application/social_links_providers.dart';
import '../../social/domain/social_network_key.dart';

/// Pantalla de administración de redes sociales: una tarjeta por red
/// (`SocialNetworkKey`), cada una con su propio switch + campo de URL +
/// botón "Guardar" (guarda ambos juntos, para no dejar un estado a
/// medias entre "activado" y "URL vieja").
class AdminSocialLinksPage extends ConsumerWidget {
  const AdminSocialLinksPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final linksAsync = ref.watch(adminSocialLinksProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Redes sociales')),
      body: SafeArea(
        child: linksAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => Center(child: Text('Error: $error')),
          data: (byKey) => ListView(
            padding: const EdgeInsets.all(16),
            children: [
              for (final key in SocialNetworkKey.values)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _SocialNetworkCard(
                    networkKey: key,
                    initialEnabled: byKey[key]?.enabled ?? false,
                    initialUrl: byKey[key]?.url ?? '',
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SocialNetworkCard extends ConsumerStatefulWidget {
  const _SocialNetworkCard({
    required this.networkKey,
    required this.initialEnabled,
    required this.initialUrl,
  });

  final SocialNetworkKey networkKey;
  final bool initialEnabled;
  final String initialUrl;

  @override
  ConsumerState<_SocialNetworkCard> createState() => _SocialNetworkCardState();
}

class _SocialNetworkCardState extends ConsumerState<_SocialNetworkCard> {
  late bool _enabled = widget.initialEnabled;
  late final TextEditingController _url = TextEditingController(text: widget.initialUrl);
  bool _saving = false;

  @override
  void dispose() {
    _url.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      await ref.read(socialLinksRepositoryProvider).saveNetwork(
            widget.networkKey,
            enabled: _enabled,
            url: _url.text.trim(),
          );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${widget.networkKey.displayName} guardado.')),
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
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(widget.networkKey.icon, color: theme.colorScheme.primary),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    widget.networkKey.displayName,
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                Switch(
                  value: _enabled,
                  onChanged: (value) => setState(() => _enabled = value),
                ),
              ],
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _url,
              keyboardType: TextInputType.url,
              decoration: const InputDecoration(
                labelText: 'URL',
                border: OutlineInputBorder(),
                isDense: true,
              ),
            ),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: _saving ? null : _save,
                icon: _saving
                    ? const SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.save_outlined, size: 18),
                label: Text(_saving ? 'Guardando...' : 'Guardar'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
