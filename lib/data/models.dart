class EpgEntry {
  const EpgEntry({required this.title, required this.start, required this.end});

  final String title;
  final DateTime start;
  final DateTime end;

  bool get isNow {
    final n = DateTime.now();
    return n.isAfter(start) && n.isBefore(end);
  }

  factory EpgEntry.fromJson(Map<String, dynamic> j) => EpgEntry(
        title: j['title'] as String? ?? '',
        start: _date(j['start']) ?? DateTime.now(),
        end: _date(j['end']) ?? DateTime.now(),
      );

  Map<String, dynamic> toJson() => {
        'title': title,
        'start': start.toIso8601String(),
        'end': end.toIso8601String(),
      };

  static DateTime? _date(Object? value) {
    if (value == null) return null;
    if (value is int) {
      return DateTime.fromMillisecondsSinceEpoch(value * 1000).toLocal();
    }
    if (value is String) {
      return DateTime.tryParse(value)?.toLocal();
    }
    return null;
  }
}

class Channel {
  const Channel({
    required this.id,
    required this.name,
    this.logo,
    this.tvgId,
    this.tags = const [],
    this.epg = const [],
  });

  final String id;
  final String name;
  final String? logo;
  final String? tvgId;
  final List<String> tags;
  final List<EpgEntry> epg;

  factory Channel.fromJson(Map<String, dynamic> j) {
    final images = j['images'];
    final ids = j['ids'];
    return Channel(
      id: '${j['id']}',
      name: j['name'] as String? ?? '',
      logo: _absolute(images is Map ? images['logo'] as String? : null),
      tvgId: ids is Map ? ids['tvg'] as String? : null,
      tags: (j['tags'] as List?)?.map((e) => '$e').toList() ?? const [],
      epg: (j['epg'] as List?)
              ?.whereType<Map>()
              .map((e) => EpgEntry.fromJson(Map<String, dynamic>.from(e)))
              .toList() ??
          const [],
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'images': logo == null ? null : {'logo': logo},
        'ids': tvgId == null ? null : {'tvg': tvgId},
        'tags': tags,
        'epg': epg.map((e) => e.toJson()).toList(),
      };

  EpgEntry? get now {
    for (final e in epg) {
      if (e.isNow) return e;
    }
    return null;
  }

  EpgEntry? get next {
    final n = DateTime.now();
    EpgEntry? best;
    for (final e in epg) {
      if (e.start.isAfter(n) && (best == null || e.start.isBefore(best.start))) {
        best = e;
      }
    }
    return best;
  }

  static String? _absolute(String? path) {
    if (path == null || path.isEmpty) return null;
    final uri = Uri.tryParse(path);
    if (uri != null && uri.hasScheme) return path;
    return Uri.parse('https://huhu.bz').resolve(path).toString();
  }
}

class CatalogPage {
  const CatalogPage({
    required this.items,
    required this.cursor,
    required this.countries,
  });

  final List<Channel> items;
  final String? cursor;
  final List<String> countries;

  factory CatalogPage.fromJson(Map<String, dynamic> j) {
    final filters = (j['features'] as Map?)?['filter'];
    Map<dynamic, dynamic>? group;
    if (filters is List) {
      for (final f in filters) {
        if (f is Map && f['id'] == 'group') {
          group = f;
          break;
        }
      }
    }
    return CatalogPage(
      items: (j['items'] as List? ?? const [])
          .whereType<Map>()
          .map((e) => Channel.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      cursor: j['nextCursor'] as String?,
      countries: (group?['values'] as List? ?? const [])
          .whereType<Map>()
          .map((v) => '${v['id']}')
          .toList(),
    );
  }
}

class StreamTarget {
  const StreamTarget({
    required this.url,
    this.fallbackUrl,
    this.name = '',
    this.headers = const {},
    this.live = false,
  });

  final String url;
  final String? fallbackUrl;
  final String name;
  final Map<String, String> headers;
  final bool live;
}
