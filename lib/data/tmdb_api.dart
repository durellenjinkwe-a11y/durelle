import 'package:dio/dio.dart';

import 'media_models.dart';

class TmdbApi {
  TmdbApi(this._dio);

  final Dio _dio;

  static const base = 'https://www.mhub.mx/tmdb';

  Future<MediaCatalogPage> catalog({
    required String type,
    String? search,
    String? cursor,
    String? sort,
    Map<String, String> filters = const {},
  }) async {
    final catalogId = type == 'video' ? 'movie' : 'series';
    final diagnostics = {
      'genre': ?filters['genre'],
      'year': ?filters['year'],
      'with_original_language': ?filters['language'],
    };
    final r = await _get(
      '/catalog/$type/$catalogId.json',
      queryParameters: {
        'region': 'FR',
        'language': 'fr',
        'search': ?(search != null && search.isNotEmpty ? search : null),
        'cursor': ?cursor,
        'sort': ?sort,
        if (diagnostics.isNotEmpty)
          'filter': diagnostics.map((k, v) => MapEntry(k, v)),
      },
    );
    return MediaCatalogPage.fromJson(
      Map<String, dynamic>.from(r.data as Map),
      type,
    );
  }

  Future<MediaItem> item({required String type, required String id}) async {
    final cleanId = id.contains(':') ? id.split(':').last : id;
    final r = await _get('/item/$type/$cleanId.json');
    return MediaItem.fromJson(
      Map<String, dynamic>.from(r.data as Map),
      fallbackType: type,
    );
  }

  Future<Response<dynamic>> _get(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      return await _dio.get(
        '$base$path',
        queryParameters: queryParameters,
      );
    } on DioException catch (e) {
      final plain = base.replaceFirst('https:', 'http:');
      if (e.type == DioExceptionType.connectionError ||
          e.type == DioExceptionType.badCertificate ||
          e.type == DioExceptionType.connectionTimeout) {
        return _dio.get(
          '$plain$path',
          queryParameters: queryParameters,
        );
      }
      rethrow;
    }
  }
}
