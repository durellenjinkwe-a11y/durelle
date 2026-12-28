import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/local_store.dart';
import '../../ui/channel_tile.dart';
import '../../ui/empty_state.dart';
import '../channels/channel_sheet.dart';
import '../settings/settings_screen.dart';

class FavoritesScreen extends ConsumerWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favorites = ref.watch(favoritesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Favoris'),
        actions: [
          IconButton(
            tooltip: 'Réglages',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const SettingsScreen(),
              ),
            ),
          ),
        ],
      ),
      body: favorites.isEmpty
          ? const EmptyState(
              icon: Icons.star_border,
              title: 'Aucun favori',
              subtitle: 'Ajoutez des chaînes avec l’étoile pour les retrouver ici.',
            )
          : ListView.builder(
              itemCount: favorites.length,
              itemBuilder: (context, i) {
                final channel = favorites[i];
                return ChannelTile(
                  channel: channel,
                  onTap: () => showChannelSheet(context, channel),
                );
              },
            ),
    );
  }
}
