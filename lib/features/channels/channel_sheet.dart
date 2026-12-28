import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/local_store.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import '../../ui/format.dart';
import '../../ui/logo.dart';
import '../player/player_screen.dart';

Future<void> showChannelSheet(BuildContext context, Channel channel) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => ChannelSheet(channel: channel),
  );
}

class ChannelSheet extends ConsumerWidget {
  const ChannelSheet({super.key, required this.channel});

  final Channel channel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favorites = ref.watch(favoritesProvider);
    final isFavorite = favorites.any((c) => c.id == channel.id);
    final maxHeight = MediaQuery.sizeOf(context).height * 0.8;

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: SafeArea(
        top: false,
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          children: [
            Row(
              children: [
                ChannelLogo(url: channel.logo, width: 96, height: 56),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        channel.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      if (channel.tags.isNotEmpty)
                        Text(
                          channel.tags.join(' · '),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: isFavorite ? 'Retirer des favoris' : 'Ajouter aux favoris',
                  icon: Icon(isFavorite ? Icons.star : Icons.star_border),
                  onPressed: () =>
                      ref.read(favoritesProvider.notifier).toggle(channel),
                ),
              ],
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              icon: const Icon(Icons.play_arrow),
              label: const Text('Regarder'),
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => PlayerScreen(
                      title: channel.name,
                      subtitle: channel.now?.title,
                      live: true,
                      resolver: () => ref.read(apiProvider).resolve(channel.id),
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 24),
            Text('Programme', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            if (channel.epg.isEmpty)
              const Text('Aucune information EPG pour cette chaîne.')
            else
              ...channel.epg.take(12).map(
                    (e) => ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      leading: Text(
                        hhmm(e.start),
                        style: Theme.of(context).textTheme.labelMedium,
                      ),
                      title: Text(
                        e.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Text(hhmm(e.end)),
                      trailing: e.isNow
                          ? Chip(
                              label: const Text('En direct'),
                              visualDensity: VisualDensity.compact,
                              labelStyle: const TextStyle(fontSize: 11),
                              padding: EdgeInsets.zero,
                            )
                          : null,
                    ),
                  ),
          ],
        ),
      ),
    );
  }
}
