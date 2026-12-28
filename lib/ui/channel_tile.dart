import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/local_store.dart';
import '../data/models.dart';
import 'logo.dart';

class ChannelTile extends ConsumerWidget {
  const ChannelTile({super.key, required this.channel, required this.onTap});

  final Channel channel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favorites = ref.watch(favoritesProvider);
    final isFavorite = favorites.any((c) => c.id == channel.id);
    final subtitle = channel.now?.title ??
        (channel.tags.isEmpty ? 'Aucun programme' : channel.tags.join(' · '));

    return ListTile(
      leading: ChannelLogo(url: channel.logo),
      title: Text(channel.name, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: isFavorite ? 'Retirer des favoris' : 'Ajouter aux favoris',
            icon: Icon(isFavorite ? Icons.star : Icons.star_border),
            onPressed: () => ref.read(favoritesProvider.notifier).toggle(channel),
          ),
          const Icon(Icons.play_arrow),
        ],
      ),
      onTap: onTap,
    );
  }
}
