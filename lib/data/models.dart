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
      name: displayChannelName(j['name'] as String? ?? ''),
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

const _specialWords = <String, String>{
  'equipe': 'Équipe',
  'ete': 'Été',
  'emeraude': 'Émeraude',
  'edition': 'Édition',
};

const _lowercaseWords = <String>{
  'de', 'du', 'des', 'la', 'le', 'les', 'el', 'al', 'et', 'en', 'au', 'aux',
  'sur', 'dans', 'pour', 'a', 'à', 'par', 'ou',
};

const _brandAcronyms = <String>{
  'TF1', 'TFX', 'TMC', 'M6', 'W9', 'NRJ', 'RMC', 'RTL', 'LCI', 'OCS',
  'MTV', 'BET', 'TV', 'AB1', 'AB3', 'RTS', 'SRF', 'ARD', 'ZDF', 'RAI',
  'TVE', 'KSA', 'SSC', 'UAE', 'USA', 'BBC', 'CNN', 'ESPN', 'HBO', 'FOX',
  'SIC', 'RTP', 'A+', 'CANAL+', 'TF1+', 'BFMTV', 'CNEWS', '6TER',
  'T18', 'RTBF', 'GULLI',
};

String displayChannelName(String raw) {
  var s = raw.trim();
  if (s.isEmpty) return s;

  final prefix = RegExp(r'^(?:\[[^\]]+\]|\([^A-Za-z0-9)]*[A-Za-z][^)]*\))\s*');
  final streamIndex = RegExp(r'\s*\(\d+\)\s*$');
  final quality = RegExp(
    r'\s*\b(?:FHD|UHD|4K|HD|SD|HDTV)\b\s*$',
    caseSensitive: false,
  );
  var previous = '';
  while (previous != s) {
    previous = s;
    s = s.replaceFirst(prefix, '').trim();
    s = s.replaceFirst(streamIndex, '').trim();
    s = s.replaceFirst(quality, '').trim();
  }
  s = s.replaceAll(RegExp(r'\s+'), ' ');
  if (s.isEmpty) return raw.trim();

  final letters = s.codeUnits.where((c) => _isLetter(c)).toList();
  if (letters.isEmpty) return s;
  final upperRatio =
      letters.where((c) => c >= 65 && c <= 90).length / letters.length;
  if (upperRatio < 0.7) return s;
  return _titleCase(s);
}

bool _isLetter(int c) =>
    (c >= 65 && c <= 90) ||
    (c >= 97 && c <= 122) ||
    c >= 192;

String _titleCase(String s) {
  final words = s.split(' ');
  final merged = <String>[];
  final ordinalSuffix = RegExp(r'^(EME|ER|ND|RE|TH)$', caseSensitive: false);
  for (var i = 0; i < words.length; i++) {
    final word = words[i];
    if (i + 1 < words.length &&
        RegExp(r'^\d+$').hasMatch(word) &&
        ordinalSuffix.hasMatch(words[i + 1])) {
      merged.add('$word${words[i + 1]}');
      i++;
    } else {
      merged.add(word);
    }
  }

  final out = <String>[];
  for (var i = 0; i < merged.length; i++) {
    final word = merged[i];
    final ordinal =
        RegExp(r'^(\d+)(EME|ER|ND|RE|TH)$', caseSensitive: false)
            .firstMatch(word);
    if (ordinal != null) {
      final suffix = ordinal.group(2)!.toLowerCase();
      out.add('${ordinal.group(1)}${suffix == 'eme' ? 'ème' : suffix}');
      continue;
    }
    if (_brandAcronyms.contains(word)) {
      out.add(word);
      continue;
    }
    final parts = word.split(RegExp(r"(?<=['’])"));
    final cased = <String>[];
    for (var j = 0; j < parts.length; j++) {
      final part = parts[j];
      if (part == "'" || part == '’') {
        cased.add(part);
        continue;
      }
      final lower = part.toLowerCase();
      if (i > 0 && j == 0 && _lowercaseWords.contains(lower)) {
        cased.add(lower);
        continue;
      }
      if (_brandAcronyms.contains(part) ||
          (part.length <= 5 &&
              part.codeUnits.any((c) => c >= 48 && c <= 57 || c == 43) &&
              part.codeUnits.every((c) =>
                  (c >= 65 && c <= 90) ||
                  (c >= 48 && c <= 57) ||
                  c == 43))) {
        cased.add(part);
        continue;
      }
      final special = _specialWords[lower];
      cased.add(
        special ??
            (lower.isEmpty
                ? part
                : '${lower.substring(0, 1).toUpperCase()}${lower.substring(1)}'),
      );
    }
    out.add(cased.join());
  }
  return out.join(' ');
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
