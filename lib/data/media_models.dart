class MediaItem {
  const MediaItem({
    required this.id,
    required this.type,
    required this.name,
    this.description,
    this.poster,
    this.backdrop,
    this.releaseDate,
    this.rating,
    this.runtime,
    this.genres = const [],
    this.ids = const {},
    this.seasons = const [],
  });

  final String id;
  final String type;
  final String name;
  final String? description;
  final String? poster;
  final String? backdrop;
  final String? releaseDate;
  final double? rating;
  final int? runtime;
  final List<String> genres;
  final Map<String, String> ids;
  final List<MediaSeason> seasons;

  bool get isSeries => type == 'series';

  int? get year {
    final raw = releaseDate;
    if (raw == null || raw.length < 4) return null;
    return int.tryParse(raw.substring(0, 4));
  }

  MediaEpisode? get firstEpisode {
    for (final season in seasons) {
      if (season.episodes.isNotEmpty) return season.episodes.first;
    }
    return null;
  }

  factory MediaItem.fromJson(Map<String, dynamic> j, {String? fallbackType}) {
    final images = j['images'];
    final ratings = j['ratings'];
    final rawIds = j['ids'];
    final ids = <String, String>{};
    if (rawIds is Map) {
      for (final entry in rawIds.entries) {
        final value = entry.value;
        if (value != null) ids['${entry.key}'] = '$value';
      }
    }

    double? rating;
    if (ratings is Map) {
      for (final key in const ['tmdb', 'imdb', 'tvdb']) {
        final value = ratings[key];
        if (value is num) {
          rating = value.toDouble();
          break;
        }
      }
    }

    final seasons = <MediaSeason>[];
    final catalogs = j['catalogs'];
    if (catalogs is List) {
      for (final season in catalogs) {
        if (season is! Map) continue;
        final number = season['season'];
        if (number is! num) continue;
        final items = season['items'];
        if (items is! List) continue;
        seasons.add(MediaSeason(
          number: number.toInt(),
          name: '${season['name'] ?? 'Saison ${number.toInt()}'}',
          episodes: items
              .whereType<Map>()
              .map((e) => MediaEpisode.fromJson(Map<String, dynamic>.from(e)))
              .where((e) => e.number > 0)
              .toList(),
        ));
      }
      seasons.sort((a, b) => a.number.compareTo(b.number));
      for (final season in seasons) {
        season.episodes.sort((a, b) => a.number.compareTo(b.number));
      }
    }

    return MediaItem(
      id: '${j['id']}',
      type: '${j['type'] ?? fallbackType ?? 'video'}',
      name: j['name'] as String? ?? '',
      description: j['description'] as String?,
      poster: _image(images, 'poster'),
      backdrop: _backdrop(images),
      releaseDate: j['releaseDate'] as String?,
      rating: rating,
      runtime: (j['runtime'] as num?)?.toInt(),
      genres: (j['genres'] as List?)?.map((e) => '$e').toList() ?? const [],
      ids: ids,
      seasons: seasons,
    );
  }

  static String? _image(Object? images, String key) {
    if (images is! Map) return null;
    final value = images[key];
    if (value is String && value.isNotEmpty) return value;
    return null;
  }

  static String? _backdrop(Object? images) {
    if (images is! Map) return null;
    final backdrops = images['backdrops'];
    if (backdrops is List && backdrops.isNotEmpty) {
      final first = backdrops.first;
      if (first is String && first.isNotEmpty) return first;
    }
    return _image(images, 'backdrop');
  }
}

class MediaSeason {
  MediaSeason({
    required this.number,
    required this.name,
    required this.episodes,
  });

  final int number;
  final String name;
  final List<MediaEpisode> episodes;
}

class MediaEpisode {
  const MediaEpisode({
    required this.id,
    required this.type,
    required this.name,
    required this.number,
    required this.season,
    this.description,
    this.thumbnail,
    this.runtime,
    this.ids = const {},
  });

  final String id;
  final String type;
  final String name;
  final int number;
  final int season;
  final String? description;
  final String? thumbnail;
  final int? runtime;
  final Map<String, String> ids;

  String get label => 'S$season E$number';

  factory MediaEpisode.fromJson(Map<String, dynamic> j) {
    final images = j['images'];
    final rawIds = j['ids'];
    final ids = <String, String>{};
    if (rawIds is Map) {
      for (final entry in rawIds.entries) {
        final value = entry.value;
        if (value != null) ids['${entry.key}'] = '$value';
      }
    }
    String? thumbnail;
    if (images is Map) {
      final value = images['thumbnail'] ?? images['poster'];
      if (value is String) thumbnail = value;
    }
    return MediaEpisode(
      id: '${j['id']}',
      type: '${j['type'] ?? 'video'}',
      name: j['name'] as String? ?? '',
      number: (j['episode'] as num?)?.toInt() ?? 0,
      season: (j['season'] as num?)?.toInt() ?? 0,
      description: j['description'] as String?,
      thumbnail: thumbnail,
      runtime: (j['runtime'] as num?)?.toInt(),
      ids: ids,
    );
  }
}

class MediaCatalogPage {
  const MediaCatalogPage({
    required this.items,
    required this.cursor,
    this.sorts = const [],
  });

  final List<MediaItem> items;
  final String? cursor;
  final List<MediaSort> sorts;

  factory MediaCatalogPage.fromJson(Map<String, dynamic> j, String type) {
    final features = j['features'];
    final sorts = <MediaSort>[];
    if (features is Map && features['sort'] is List) {
      for (final entry in features['sort'] as List) {
        if (entry is Map) {
          sorts.add(MediaSort(
            id: '${entry['id']}',
            name: '${entry['name'] ?? entry['id']}',
          ));
        }
      }
    }
    return MediaCatalogPage(
      items: (j['items'] as List? ?? const [])
          .whereType<Map>()
          .map((e) => MediaItem.fromJson(
                Map<String, dynamic>.from(e),
                fallbackType: type,
              ))
          .toList(),
      cursor: j['nextCursor']?.toString(),
      sorts: sorts,
    );
  }
}

class MediaSort {
  const MediaSort({required this.id, required this.name});

  final String id;
  final String name;
}

class MediaSource {
  const MediaSource({
    required this.url,
    required this.name,
    this.quality,
    this.languages = const [],
  });

  final String url;
  final String name;
  final String? quality;
  final List<String> languages;

  factory MediaSource.fromJson(Map<String, dynamic> j) => MediaSource(
        url: j['url'] as String? ?? '',
        name: j['name'] as String? ?? 'Source',
        quality: j['quality'] as String?,
        languages: (j['languages'] as List?)?.map((e) => '$e').toList() ?? const [],
      );
}
