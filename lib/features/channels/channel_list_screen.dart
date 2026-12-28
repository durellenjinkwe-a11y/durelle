import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/catalog_pager.dart';
import '../../ui/channel_tile.dart';
import '../../ui/empty_state.dart';
import 'channel_sheet.dart';

class ChannelListScreen extends ConsumerStatefulWidget {
  const ChannelListScreen({super.key});

  @override
  ConsumerState<ChannelListScreen> createState() => _ChannelListScreenState();
}

class _ChannelListScreenState extends ConsumerState<ChannelListScreen> {
  final _scroll = ScrollController();
  String? _country;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      if (_scroll.position.extentAfter < 600) {
        ref.read(pagerProvider.notifier).load();
      }
    });
    Future.microtask(() => ref.read(pagerProvider.notifier).load(reset: true));
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(pagerProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Chaînes'),
        actions: [
          if (state.loading)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Center(
                child: SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            ),
          PopupMenuButton<String?>(
            tooltip: 'Pays',
            onSelected: (v) {
              _country = v;
              ref.read(pagerProvider.notifier).load(reset: true, country: v);
            },
            itemBuilder: (_) => [
              PopupMenuItem<String?>(
                value: null,
                child: Row(
                  children: [
                    if (_country == null) const Icon(Icons.check, size: 18),
                    const SizedBox(width: 8),
                    const Text('Tous les pays'),
                  ],
                ),
              ),
              ...state.countries.map(
                (c) => PopupMenuItem<String?>(
                  value: c,
                  child: Row(
                    children: [
                      if (_country == c) const Icon(Icons.check, size: 18),
                      const SizedBox(width: 8),
                      Text(c),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
      body: _buildBody(state),
    );
  }

  Widget _buildBody(CatalogState state) {
    if (state.items.isEmpty) {
      if (state.loading) {
        return const Center(child: CircularProgressIndicator());
      }
      if (state.error != null) {
        return _Error(
          message: state.error!,
          onRetry: () => ref.read(pagerProvider.notifier).load(reset: true),
        );
      }
      return const EmptyState(
        icon: Icons.tv_off,
        title: 'Aucune chaîne',
        subtitle: 'Le catalogue est vide pour ce filtre.',
      );
    }

    return RefreshIndicator(
      onRefresh: () =>
          ref.read(pagerProvider.notifier).load(reset: true, country: _country),
      child: ListView.builder(
        controller: _scroll,
        itemCount: state.items.length + 1,
        itemBuilder: (context, i) {
          if (i >= state.items.length) {
            if (state.error != null) {
              return _Error(
                message: state.error!,
                compact: true,
                onRetry: () => ref.read(pagerProvider.notifier).load(),
              );
            }
            if (state.loading) {
              return const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: CircularProgressIndicator()),
              );
            }
            return const SizedBox(height: 48);
          }
          final channel = state.items[i];
          return ChannelTile(
            channel: channel,
            onTap: () => showChannelSheet(context, channel),
          );
        },
      ),
    );
  }
}

class _Error extends StatelessWidget {
  const _Error({required this.message, required this.onRetry, this.compact = false});

  final String message;
  final VoidCallback onRetry;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final content = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.cloud_off, size: 40),
        const SizedBox(height: 12),
        Text(
          message,
          textAlign: TextAlign.center,
          maxLines: 4,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 12),
        FilledButton(onPressed: onRetry, child: const Text('Réessayer')),
      ],
    );
    if (compact) {
      return Padding(padding: const EdgeInsets.all(24), child: content);
    }
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: content,
      ),
    );
  }
}
