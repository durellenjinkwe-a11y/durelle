import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

import 'media_models.dart';
import 'models.dart';

class VodApi {
  VodApi(this._dio);

  final Dio _dio;

  static const base = 'https://huhu.bz/vod';

  final Dio _fetchDio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 30),
      responseType: ResponseType.bytes,
      validateStatus: (_) => true,
      followRedirects: true,
    ),
  );

  Future<List<MediaSource>> sources({
    required String type,
    required String sourceId,
    Map<String, String> extraIds = const {},
  }) async {
    final ids = extraIds.entries
        .where((e) => e.value.isNotEmpty && !e.value.contains(','))
        .map((e) => '${e.key}:${e.value}')
        .join(',');
    final r = await _dio.get(
      '$base/source/$type/$sourceId.json',
      queryParameters: {
        'region': 'FR',
        'language': 'fr',
        if (ids.isNotEmpty) 'ids': ids,
      },
    );
    final data = Map<String, dynamic>.from(r.data as Map);
    return (data['sources'] as List? ?? const [])
        .whereType<Map>()
        .map((e) => MediaSource.fromJson(Map<String, dynamic>.from(e)))
        .where((s) => s.url.isNotEmpty)
        .toList();
  }

  Future<StreamTarget> resolveEmbed(String embedUrl) async {
    var data = await _request({
      'url': embedUrl,
      'region': 'FR',
      'language': 'fr',
    });

    for (var hop = 0; hop < 32; hop++) {
      final clientFetch = data['clientFetch'];
      if (clientFetch is! Map) break;
      final payload = await _performClientFetch(
        Map<String, dynamic>.from(clientFetch),
      );
      data = await _postClientFetch(payload);
    }

    final url = data['url'] as String?;
    if (url == null || url.isEmpty) {
      throw StateError('Aucun flux lisible retourné par la source.');
    }
    final rawHeaders = data['headers'];
    final headers = <String, String>{};
    if (rawHeaders is Map) {
      for (final entry in rawHeaders.entries) {
        final value = entry.value;
        if (value != null) headers['${entry.key}'] = '$value';
      }
    }
    return StreamTarget(
      url: url,
      name: '${data['format'] ?? ''}',
      headers: headers,
      live: data['live'] == true,
    );
  }

  Future<Map<String, dynamic>> _request(Map<String, dynamic> params) async {
    final r = await _dio.get('$base/resolve', queryParameters: params);
    return Map<String, dynamic>.from(r.data as Map);
  }

  Future<Map<String, dynamic>> _postClientFetch(
    Map<String, dynamic> payload,
  ) async {
    final r = await _dio.post('$base/client-fetch', data: payload);
    return Map<String, dynamic>.from(r.data as Map);
  }

  Future<Map<String, dynamic>> _performClientFetch(
    Map<String, dynamic> clientFetch,
  ) async {
    final url = clientFetch['url'] as String?;
    if (url == null || url.isEmpty) {
      throw StateError('Client-fetch sans URL.');
    }
    final method = '${clientFetch['method'] ?? 'GET'}';
    final rawHeaders = clientFetch['headers'];
    final headers = <String, String>{};
    if (rawHeaders is Map) {
      for (final entry in rawHeaders.entries) {
        final value = entry.value;
        if (value != null) headers['${entry.key}'] = '$value';
      }
    }
    final body = clientFetch['body'];
    final response = await _fetchDio.request<List<int>>(
      url,
      data: body,
      options: Options(method: method, headers: headers),
    );

    final bytes = Uint8List.fromList(response.data ?? const []);
    final contentType = response.headers.value('content-type') ?? '';
    final isText = RegExp(r'text/|json|xml|javascript').hasMatch(contentType);
    final payloadHeaders = <String, String>{};
    response.headers.forEach((name, values) {
      payloadHeaders[name] = values.join(', ');
    });

    return {
      'id': clientFetch['id'],
      'status': response.statusCode ?? 0,
      'url': response.realUri.toString(),
      'headers': payloadHeaders,
      'body': isText
          ? utf8.decode(bytes, allowMalformed: true)
          : base64Encode(bytes),
      'encoding': isText ? 'utf-8' : 'base64',
    };
  }
}
