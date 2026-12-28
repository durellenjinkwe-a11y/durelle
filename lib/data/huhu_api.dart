import 'package:dio/dio.dart';

import 'models.dart';

class HuhuApi {
  HuhuApi(this._dio);

  final Dio _dio;

  static const base = 'https://huhu.bz/live';
  static const cdn = 'https://dh1d0x4vhplnwwy.fu8oefd4v2dvlmaarur6crfp.com';

  Future<CatalogPage> catalog({
    String? cursor,
    String? search,
    String? country,
  }) async {
    final searchValue =
        (search != null && search.isNotEmpty) ? search : null;
    final countryValue =
        (country != null && country.isNotEmpty) ? country : null;
    final r = await _dio.get(
      '$base/catalog/live/channels.json',
      queryParameters: {
        'region': 'FR',
        'language': 'fr',
        'search': ?searchValue,
        'filter[group]': ?countryValue,
        'cursor': ?cursor,
      },
    );
    return CatalogPage.fromJson(Map<String, dynamic>.from(r.data as Map));
  }

  Future<StreamTarget> resolve(String id) async {
    final r = await _dio.get(
      '$base/resolve',
      queryParameters: {
        'url': '$base/play/$id',
        'region': 'FR',
        'language': 'fr',
      },
    );
    final data = Map<String, dynamic>.from(r.data as Map);
    final raw = data['url'] as String? ?? '';
    final proxied = raw.replaceFirst(RegExp(r'^http://[^/]+'), cdn);
    return StreamTarget(
      url: proxied,
      fallbackUrl: proxied == raw ? null : raw,
      name: data['name'] as String? ?? '',
    );
  }
}

Dio buildDio() => Dio(
      BaseOptions(
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 20),
        headers: {
          'Referer': 'https://huhu.bz/',
          'Origin': 'https://huhu.bz',
          'Accept': 'application/json',
        },
      ),
    );
