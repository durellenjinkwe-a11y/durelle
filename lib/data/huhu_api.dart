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
    final headers = <String, String>{};
    if (data['headers'] is Map) {
      for (final entry in (data['headers'] as Map).entries) {
        if (entry.value != null) headers['${entry.key}'] = '${entry.value}';
      }
    }
    return StreamTarget(
      url: raw,
      fallbackUrl: proxied == raw ? null : proxied,
      name: data['name'] as String? ?? '',
      headers: headers,
      live: data['live'] == true,
    );
  }
}

class _RetryInterceptor extends Interceptor {
  _RetryInterceptor(this._dio);

  final Dio _dio;

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final retryable = err.type == DioExceptionType.connectionTimeout ||
        err.type == DioExceptionType.sendTimeout ||
        err.type == DioExceptionType.receiveTimeout ||
        err.type == DioExceptionType.connectionError ||
        (err.type == DioExceptionType.badResponse &&
            (err.response?.statusCode ?? 0) >= 500);
    final attempts = err.requestOptions.extra['retries'] as int? ?? 0;
    if (retryable &&
        attempts < 1 &&
        err.requestOptions.method == 'GET' &&
        err.requestOptions.cancelToken?.isCancelled != true) {
      await Future<void>.delayed(const Duration(milliseconds: 350));
      try {
        final response = await _dio.fetch(
          err.requestOptions.copyWith(
            extra: {...err.requestOptions.extra, 'retries': attempts + 1},
          ),
        );
        handler.resolve(response);
        return;
      } catch (_) {}
    }
    handler.next(err);
  }
}

Dio buildDio() {
  final dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 15),
      sendTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 30),
      headers: {
        'Referer': 'https://huhu.bz/',
        'Origin': 'https://huhu.bz',
        'Accept': 'application/json',
      },
    ),
  );
  dio.interceptors.add(_RetryInterceptor(dio));
  return dio;
}
