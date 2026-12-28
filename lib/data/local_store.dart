import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'models.dart';

class FavoritesNotifier extends Notifier<List<Channel>> {
  static const _key = 'favorites_v1';
  SharedPreferences? _prefs;

  @override
  List<Channel> build() {
    Future.microtask(_restore);
    return const [];
  }

  bool contains(String id) => state.any((c) => c.id == id);

  Future<void> _restore() async {
    _prefs ??= await SharedPreferences.getInstance();
    final raw = _prefs!.getStringList(_key) ?? const [];
    final list = <Channel>[];
    for (final s in raw) {
      try {
        list.add(Channel.fromJson(
          Map<String, dynamic>.from(jsonDecode(s) as Map),
        ));
      } catch (_) {
        // ignore corrupted entries
      }
    }
    state = list;
  }

  Future<void> toggle(Channel channel) async {
    final list = [...state];
    final i = list.indexWhere((c) => c.id == channel.id);
    if (i >= 0) {
      list.removeAt(i);
    } else {
      list.insert(0, channel);
    }
    state = list;
    await _persist(list);
  }

  Future<void> clear() async {
    state = const [];
    await _persist(const []);
  }

  Future<void> _persist(List<Channel> list) async {
    _prefs ??= await SharedPreferences.getInstance();
    await _prefs!.setStringList(
      _key,
      list.map((c) => jsonEncode(c.toJson())).toList(),
    );
  }
}

final favoritesProvider =
    NotifierProvider<FavoritesNotifier, List<Channel>>(FavoritesNotifier.new);
