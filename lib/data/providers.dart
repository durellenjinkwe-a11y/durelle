import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'huhu_api.dart';
import 'tmdb_api.dart';
import 'vod_api.dart';

final dioProvider = Provider<Dio>((ref) => buildDio());

final apiProvider = Provider<HuhuApi>((ref) => HuhuApi(ref.watch(dioProvider)));

final tmdbApiProvider =
    Provider<TmdbApi>((ref) => TmdbApi(ref.watch(dioProvider)));

final vodApiProvider =
    Provider<VodApi>((ref) => VodApi(ref.watch(dioProvider)));
