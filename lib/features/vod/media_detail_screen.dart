import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/media_models.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import '../../data/vod_api.dart';
import '../../ui/errors.dart';
import '../../ui/theme.dart';
import '../../playback/stream_controller.dart';
import '../player/player_screen.dart';

class MediaDetailScreen extends ConsumerStatefulWidget {
  const MediaDetailScreen({super.key, required this.item});

  final MediaItem item;

  @override
  ConsumerState<MediaDetailScreen> createState() => _MediaDetailScreenState();
}

class _MediaDetailScreenState extends ConsumerState<MediaDetailScreen> {
  MediaItem? _detail;
  bool _loading = true;
  String? _error;
  int? _season;

  @override
  void initState() {
    super.initState();
    Future.microtask(_fetch);
  }

  Future<void> _fetch() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final detail = await ref.read(tmdbApiProvider).item(
            type: widget.item.type,
            id: widget.item.id,
          );
      if (!mounted) return;
      setState(() {
        _detail = detail;
        _season = detail.seasons.isNotEmpty ? detail.seasons.first.number : null;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = friendlyError(e);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final detail = _detail;
    return Scaffold(
      body: _loading
          ? _LoadingDetail(title: widget.item.name)
          : _error != null
              ? _DetailError(message: _error!, onRetry: _fetch)
              : _buildDetail(detail!),
    );
  }

  Widget _buildDetail(MediaItem detail) {
    final backdrops = detail.backdrop;
    MediaSeason? season;
    for (final candidate in detail.seasons) {
      if (candidate.number == _season) {
        season = candidate;
        break;
      }
    }
    final episodes = season?.episodes ?? const <MediaEpisode>[];

    return CustomScrollView(
      slivers: [
        SliverAppBar(
          expandedHeight: 320,
          pinned: true,
          stretch: true,
          flexibleSpace: FlexibleSpaceBar(
            titlePadding: const EdgeInsetsDirectional.only(
              start: 56,
              bottom: 16,
              end: 16,
            ),
            title: Text(
              detail.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            background: Stack(
              fit: StackFit.expand,
              children: [
                if (backdrops != null)
                  CachedNetworkImage(
                    imageUrl: backdrops,
                    fit: BoxFit.cover,
                    errorWidget: (_, _, _) => const ColoredBox(
                      color: durelleSurfaceHigh,
                    ),
                  )
                else
                  const ColoredBox(color: durelleSurfaceHigh),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Colors.transparent, Color(0xFF0E1116)],
                      stops: [0.35, 1],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (detail.poster != null)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: CachedNetworkImage(
                      imageUrl: detail.poster!,
                      width: 110,
                      height: 165,
                      fit: BoxFit.cover,
                      errorWidget: (_, _, _) => const SizedBox(
                        width: 110,
                        height: 165,
                        child: ColoredBox(
                          color: durelleSurfaceHigh,
                          child: Icon(Icons.movie_outlined),
                        ),
                      ),
                    ),
                  ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        detail.name,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          if (detail.isSeries) const _MetaPill(text: 'Série'),
                          if (!detail.isSeries) const _MetaPill(text: 'Film'),
                          if (detail.year != null)
                            _MetaPill(text: '${detail.year}'),
                          if (detail.rating != null)
                            _MetaPill(
                              text: '★ ${detail.rating!.toStringAsFixed(1)}',
                            ),
                          if (detail.runtime != null)
                            _MetaPill(text: _runtimeLabel(detail.runtime!)),
                        ],
                      ),
                      const SizedBox(height: 12),
                      if (detail.genres.isNotEmpty)
                        Text(
                          detail.genres.join(' · '),
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (detail.description != null &&
                    detail.description!.isNotEmpty) ...[
                  Text(
                    detail.description!,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 16),
                ],
                if (!detail.isSeries)
                  FilledButton.icon(
                    icon: const Icon(Icons.play_arrow),
                    label: const Text('Regarder le film'),
                    onPressed: () => _chooseSource(detail, null),
                  ),
              ],
            ),
          ),
        ),
        if (detail.isSeries)
          SliverToBoxAdapter(
            child: _Seasons(
              seasons: detail.seasons,
              selected: _season,
              onSelect: (value) => setState(() => _season = value),
            ),
          ),
        if (detail.isSeries && episodes.isNotEmpty)
          SliverList.builder(
            itemCount: episodes.length,
            itemBuilder: (context, index) {
              final episode = episodes[index];
              return _EpisodeTile(
                episode: episode,
                onTap: () => _chooseSource(detail, episode),
              );
            },
          ),
        if (detail.isSeries && detail.seasons.isEmpty)
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text('Aucun épisode disponible pour cette série.'),
            ),
          ),
        const SliverToBoxAdapter(child: SizedBox(height: 32)),
      ],
    );
  }

  Future<void> _chooseSource(MediaItem detail, MediaEpisode? episode) async {
    final vod = ref.read(vodApiProvider);
    final sourceId = episode != null
        ? 'tmdb:${episode.ids['tmdb'] ?? episode.id}'
        : 'tmdb:${detail.ids['tmdb'] ?? detail.id}';
    final extraIds = <String, String>{};
    final imdb = detail.ids['imdb'];
    if (imdb != null && imdb.isNotEmpty) extraIds['imdb'] = imdb;

    Future<List<MediaSource>> load() => vod.sources(
          type: 'video',
          sourceId: sourceId,
          extraIds: extraIds,
        );

    final status = ValueNotifier<String>('Préparation du flux…');

    Future<TargetResolver?> pickResolver() async {
      final choice = await showModalBottomSheet<_SourceChoice>(
        context: context,
        isScrollControlled: true,
        showDragHandle: true,
        builder: (_) => _SourceSheet(
          title: episode == null
              ? detail.name
              : '${detail.name} · ${episode.label}',
          load: load,
        ),
      );
      if (choice == null) return null;
      final ordered = [
        choice.source,
        ...choice.sources.where((s) => s.url != choice.source.url),
      ];
      return () => _resolveFirst(vod, ordered, status);
    }

    final resolver = await pickResolver();
    if (resolver == null || !mounted) return;

    final dialog = _ResolvingDialog.show(context, status);
    String? failure;
    try {
      await resolver();
    } catch (e) {
      failure = friendlyError(e);
    }
    if (!mounted) {
      status.dispose();
      return;
    }
    dialog.close();
    if (failure != null) {
      status.dispose();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Lecture impossible : $failure')),
      );
      return;
    }
    if (!mounted) {
      status.dispose();
      return;
    }
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PlayerScreen(
          title: detail.name,
          subtitle: episode?.label,
          live: false,
          resolver: resolver,
          onPickSource: pickResolver,
        ),
      ),
    );
    status.dispose();
  }

  Future<StreamTarget> _resolveFirst(
    VodApi vod,
    List<MediaSource> sources,
    ValueNotifier<String> status,
  ) async {
    Object? lastError;
    for (var i = 0; i < sources.length; i++) {
      status.value = 'Connexion à la source ${i + 1}/${sources.length}…';
      try {
        return await vod.resolveEmbed(sources[i].url);
      } catch (e) {
        lastError = e;
      }
    }
    final reason = lastError == null ? '' : ' ${friendlyError(lastError)}';
    throw StateError('Aucune source lisible pour ce titre.$reason');
  }
}

String _runtimeLabel(int minutes) {
  if (minutes < 60) return '$minutes min';
  final hours = minutes ~/ 60;
  final rest = minutes % 60;
  return rest == 0 ? '$hours h' : '$hours h $rest';
}

class _MetaPill extends StatelessWidget {
  const _MetaPill({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(text, style: const TextStyle(fontSize: 12)),
    );
  }
}

class _Seasons extends StatelessWidget {
  const _Seasons({
    required this.seasons,
    required this.selected,
    required this.onSelect,
  });

  final List<MediaSeason> seasons;
  final int? selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    if (seasons.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 0, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Saisons', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          SizedBox(
            height: 40,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: seasons.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final season = seasons[index];
                return ChoiceChip(
                  label: Text(season.name),
                  selected: selected == season.number,
                  onSelected: (_) => onSelect(season.number),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _EpisodeTile extends StatelessWidget {
  const _EpisodeTile({required this.episode, required this.onTap});

  final MediaEpisode episode;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: SizedBox(
                width: 124,
                height: 72,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (episode.thumbnail != null)
                      CachedNetworkImage(
                        imageUrl: episode.thumbnail!,
                        fit: BoxFit.cover,
                        errorWidget: (_, _, _) => const ColoredBox(
                          color: durelleSurfaceHigh,
                          child: Icon(Icons.play_circle_outline),
                        ),
                      )
                    else
                      const ColoredBox(
                        color: durelleSurfaceHigh,
                        child: Icon(Icons.play_circle_outline),
                      ),
                    Align(
                      alignment: Alignment.bottomLeft,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        color: Colors.black.withValues(alpha: 0.7),
                        child: Text(
                          episode.label,
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    episode.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  if (episode.description != null)
                    Text(
                      episode.description!,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  if (episode.runtime != null)
                    Text(
                      _runtimeLabel(episode.runtime!),
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                ],
              ),
            ),
            const Icon(Icons.play_circle_outline),
          ],
        ),
      ),
    );
  }
}

class _SourceSheet extends StatefulWidget {
  const _SourceSheet({required this.title, required this.load});

  final String title;
  final Future<List<MediaSource>> Function() load;

  @override
  State<_SourceSheet> createState() => _SourceSheetState();
}

class _SourceSheetState extends State<_SourceSheet> {
  late Future<List<MediaSource>> _future;

  @override
  void initState() {
    super.initState();
    _future = widget.load();
  }

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.sizeOf(context).height * 0.7;
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: height),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Sources', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 4),
                  Text(
                    widget.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            Flexible(
              child: FutureBuilder<List<MediaSource>>(
                future: _future,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Impossible de charger les sources.\n'
                              '${friendlyError(snapshot.error!)}',
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 12),
                            FilledButton(
                              onPressed: () => setState(() {
                                _future = widget.load();
                              }),
                              child: const Text('Réessayer'),
                            ),
                          ],
                        ),
                      ),
                    );
                  }
                  final sources = snapshot.data ?? const [];
                  if (sources.isEmpty) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: Text('Aucune source disponible pour ce titre.'),
                      ),
                    );
                  }
                  return ListView.builder(
                    shrinkWrap: true,
                    itemCount: sources.length,
                    itemBuilder: (context, index) {
                      final source = sources[index];
                      final details = [
                        if (source.quality != null) source.quality!,
                        if (source.languages.isNotEmpty)
                          source.languages.join(', '),
                      ].join(' · ');
                      return ListTile(
                        leading: const Icon(Icons.play_circle_outline),
                        title: Text(source.name),
                        subtitle: details.isEmpty ? null : Text(details),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => Navigator.of(context).pop(
                              _SourceChoice(
                                source: source,
                                sources: sources,
                              ),
                            ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SourceChoice {
  const _SourceChoice({required this.source, required this.sources});

  final MediaSource source;
  final List<MediaSource> sources;
}

class _ResolvingDialog {
  _ResolvingDialog._(this._context);

  final BuildContext _context;

  static _ResolvingDialog show(
    BuildContext context,
    ValueListenable<String> status,
  ) {
    final dialog = _ResolvingDialog._(context);
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        content: ValueListenableBuilder<String>(
          valueListenable: status,
          builder: (context, text, _) => Row(
            children: [
              const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
              const SizedBox(width: 16),
              Expanded(child: Text(text)),
            ],
          ),
        ),
      ),
    );
    return dialog;
  }

  void close() {
    Navigator.of(_context, rootNavigator: true).pop();
  }
}

class _LoadingDetail extends StatelessWidget {
  const _LoadingDetail({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: 16),
          Text(title, style: Theme.of(context).textTheme.titleMedium),
        ],
      ),
    );
  }
}

class _DetailError extends StatelessWidget {
  const _DetailError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off, size: 48),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton(onPressed: onRetry, child: const Text('Réessayer')),
          ],
        ),
      ),
    );
  }
}
