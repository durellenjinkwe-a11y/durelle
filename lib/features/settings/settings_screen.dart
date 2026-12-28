import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/local_store.dart';
import '../../data/messaging.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favorites = ref.watch(favoritesProvider);
    final displayName = ref.watch(displayNameProvider);
    final rooms = ref.watch(chatRoomsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Réglages')),
      body: ListView(
        children: [
          const _SectionHeader('Profil'),
          ListTile(
            leading: const Icon(Icons.person_outline),
            title: const Text('Pseudo'),
            subtitle: Text(displayName),
            trailing: const Icon(Icons.edit_outlined),
            onTap: () => _editName(context, ref, displayName),
          ),
          ListTile(
            leading: const Icon(Icons.forum_outlined),
            title: const Text('Salons de discussion'),
            subtitle: Text('${rooms.length} salon(s) enregistré(s)'),
          ),
          const Divider(),
          const _SectionHeader('Chaînes favorites'),
          ListTile(
            leading: const Icon(Icons.star),
            title: Text('${favorites.length} chaîne(s)'),
            subtitle: const Text('Enregistrées sur cet appareil'),
          ),
          ListTile(
            leading: const Icon(Icons.delete_outline),
            title: const Text('Vider les favoris'),
            enabled: favorites.isNotEmpty,
            onTap: favorites.isEmpty
                ? null
                : () async {
                    final ok = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text('Vider les favoris ?'),
                        content: const Text(
                          'Toutes les chaînes enregistrées seront supprimées.',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(ctx, false),
                            child: const Text('Annuler'),
                          ),
                          FilledButton(
                            onPressed: () => Navigator.pop(ctx, true),
                            child: const Text('Vider'),
                          ),
                        ],
                      ),
                    );
                    if (ok == true) {
                      await ref.read(favoritesProvider.notifier).clear();
                    }
                  },
          ),
          const Divider(),
          const _SectionHeader('À propos'),
          const ListTile(
            leading: Icon(Icons.info_outline),
            title: Text('Durelle'),
            subtitle: Text(
              'Client natif huhu.bz : direct, séries et films, messagerie.',
            ),
          ),
          const ListTile(
            leading: Icon(Icons.cloud_outlined),
            title: Text('Sources'),
            subtitle: Text(
              'Catalogue https://huhu.bz/live · Métadonnées mhub.mx · '
              'Salons ntfy.sh',
            ),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 8, 16, 24),
            child: Text(
              'Les salons de discussion sont publics. Ne partagez pas '
              'd’informations sensibles et utilisez un pseudo plutôt que '
              'votre nom complet.',
              style: TextStyle(fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _editName(
    BuildContext context,
    WidgetRef ref,
    String current,
  ) async {
    final controller = TextEditingController(text: current);
    final value = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Votre pseudo'),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLength: 24,
          decoration: const InputDecoration(
            labelText: 'Pseudo affiché dans les salons',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, controller.text.trim()),
            child: const Text('Enregistrer'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (value != null && value.isNotEmpty) {
      await ref.read(displayNameProvider.notifier).set(value);
    }
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Text(
        label.toUpperCase(),
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              letterSpacing: 1.2,
              fontWeight: FontWeight.w700,
            ),
      ),
    );
  }
}
