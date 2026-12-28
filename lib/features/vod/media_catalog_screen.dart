import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/media_models.dart';
import '../../data/providers.dart';
import '../../ui/empty_state.dart';
import '../../ui/errors.dart';
import '../../ui/theme.dart';
import 'media_detail_screen.dart';

class MediaCatalogScreen extends ConsumerStatefulWidget {
  const MediaCatalogScreen({super.key});

  @override
  ConsumerState<MediaCatalogScreen> createState() => _MediaCatalogScreenState();
}

class _MediaCatalogScreenState extends ConsumerState<MediaCatalogScreen> {
  final _scroll = ScrollController();
  final _searchController = TextEditingController();
  Timer? _debounce;

  String _type = 'series';
  String _search = '';
  String? _sort;
  List<MediaItem> _items = const [];
  List<MediaSort> _sorts = const [];
  String? _cursor;
  bool _loading = false;
  bool _done = false;
  String? _error;
  int _seq = 0;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      if (_scroll.position.extentAfter < 700) _load();
    });
    Future.microtask(() => _load(reset: true));
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _scroll.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 450), () {
      if (!mounted) return;
      _search = value.trim();
      _load(reset: true);
    });
  }

  void _setType(String type) {
    if (_type == type) return;
    setState(() {
      _type = type;
      _sort = null;
    });
    _load(reset: true);
  }

  Future<void> _load({bool reset = false}) async {
    if (reset) {
      _seq++;
      _items = const [];
      _cursor = null;
      _done = false;
      _error = null;
      _loading = false;
    }
    if (_loading || _done) return;
    final seq = _seq;
    setState(() => _loading = true);
    try {
      final page = await ref.read(tmdbApiProvider).catalog(
            type: _type,
            search: _search,
            cursor: reset ? null : _cursor,
            sort: _sort,
          );
      if (!mounted || seq != _seq) return;
      setState(() {
        _items = [..._items, ...page.items];
        _cursor = page.cursor;
        _done = page.cursor == null;
        _sorts = page.sorts.isNotEmpty ? page.sorts : _sorts;
        _loading = false;
      });
    } catch (e) {
      if (!mounted || seq != _seq) return;
      setState(() {
        _loading = false;
        _error = friendlyError(e);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Séries & films'),
        actions: [
          if (_sorts.isNotEmpty)
            PopupMenuButton<String?>(
              tooltip: 'Trier',
              icon: const Icon(Icons.sort),
              onSelected: (value) {
                setState(() => _sort = value);
                _load(reset: true);
              },
              itemBuilder: (_) => [
                const PopupMenuItem(value: null, child: Text('Par défaut')),
                ..._sorts.map(
                  (s) => PopupMenuItem(value: s.id, child: Text(s.name)),
                ),
              ],
            ),
        ],
      ),
      body: Column(
        children: [
          _Header(
            type: _type,
            onType: _setType,
            controller: _searchController,
            onSearch: _onSearchChanged,
          ),
          Expanded(child: _buildBody()),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_items.isEmpty) {
      if (_loading) return const Center(child: CircularProgressIndicator());
      if (_error != null) {
        return _ErrorView(
          message: _error!,
          onRetry: () => _load(reset: true),
        );
      }
      return EmptyState(
        icon: Icons.movie_outlined,
        title: _type == 'series' ? 'Aucune série' : 'Aucun film',
        subtitle: _search.isEmpty
            ? 'Le catalogue est vide pour le moment.'
            : 'Aucun résultat pour « $_search ».',
      );
    }

    return RefreshIndicator(
      onRefresh: () => _load(reset: true),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final columns = _columnsFor(constraints.maxWidth);
          return GridView.builder(
            controller: _scroll,
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: columns,
              childAspectRatio: 0.58,
              crossAxisSpacing: 12,
              mainAxisSpacing: 16,
            ),
            itemCount: _items.length + (_loading || _error != null ? 1 : 0),
            itemBuilder: (context, index) {
              if (index >= _items.length) {
                if (_error != null) {
                  return _ErrorView(
                    compact: true,
                    message: _error!,
                    onRetry: () => _load(),
                  );
                }
                return const Center(child: CircularProgressIndicator());
              }
              final item = _items[index];
              return _PosterCard(
                item: item,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => MediaDetailScreen(item: item),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  int _columnsFor(double width) {
    if (width < 480) return 2;
    if (width < 760) return 3;
    if (width < 1100) return 4;
    if (width < 1500) return 6;
    return 8;
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.type,
    required this.onType,
    required this.controller,
    required this.onSearch,
  });

  final String type;
  final ValueChanged<String> onType;
  final TextEditingController controller;
  final ValueChanged<String> onSearch;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: Column(
        children: [
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(
                value: 'series',
                label: Text('Séries'),
                icon: Icon(Icons.tv_outlined),
              ),
              ButtonSegment(
                value: 'video',
                label: Text('Films'),
                icon: Icon(Icons.movie_outlined),
              ),
            ],
            selected: {type},
            onSelectionChanged: (values) => onType(values.first),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: controller,
            onChanged: onSearch,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: type == 'series'
                  ? 'Rechercher une série…'
                  : 'Rechercher un film…',
              prefixIcon: const Icon(Icons.search),
              isDense: true,
              filled: true,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PosterCard extends StatelessWidget {
  const _PosterCard({required this.item, required this.onTap});

  final MediaItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final rating = item.rating;
    return Semantics(
      button: true,
      label: '${item.name}${item.year == null ? '' : ', ${item.year}'}',
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (item.poster != null)
                      CachedNetworkImage(
                        imageUrl: item.poster!,
                        fit: BoxFit.cover,
                        placeholder: (_, _) => const ColoredBox(
                          color: durelleSurfaceHigh,
                          child: Center(child: CircularProgressIndicator()),
                        ),
                        errorWidget: (_, _, _) => const ColoredBox(
                          color: durelleSurfaceHigh,
                          child: Center(child: Icon(Icons.movie_outlined)),
                        ),
                      )
                    else
                      const ColoredBox(
                        color: durelleSurfaceHigh,
                        child: Center(child: Icon(Icons.movie_outlined)),
                      ),
                    if (rating != null)
                      Positioned(
                        left: 8,
                        top: 8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.7),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.star, size: 12),
                              const SizedBox(width: 4),
                              Text(
                                rating.toStringAsFixed(1),
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              item.name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w600, height: 1.2),
            ),
            if (item.year != null)
              Text(
                '${item.year}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
          ],
        ),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({
    required this.message,
    required this.onRetry,
    this.compact = false,
  });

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
