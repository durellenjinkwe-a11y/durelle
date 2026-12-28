import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../ui/errors.dart';
import 'models.dart';
import 'providers.dart';

class CatalogState {
  const CatalogState({
    this.items = const [],
    this.cursor,
    this.loading = false,
    this.done = false,
    this.error,
    this.countries = const [],
  });

  final List<Channel> items;
  final String? cursor;
  final bool loading;
  final bool done;
  final String? error;
  final List<String> countries;

  CatalogState copyWith({
    List<Channel>? items,
    String? cursor,
    bool? loading,
    bool? done,
    String? error,
    bool clearError = false,
    List<String>? countries,
  }) =>
      CatalogState(
        items: items ?? this.items,
        cursor: cursor ?? this.cursor,
        loading: loading ?? this.loading,
        done: done ?? this.done,
        error: clearError ? null : (error ?? this.error),
        countries: countries ?? this.countries,
      );
}

class CatalogPager extends Notifier<CatalogState> {
  String? _country;
  String? _search;

  @override
  CatalogState build() => const CatalogState();

  Future<void> load({
    bool reset = false,
    String? search,
    String? country,
  }) async {
    if (reset) {
      if (state.loading) return;
      _country = country;
      _search = search;
      state = CatalogState(countries: state.countries);
    } else {
      if (state.loading || state.done) return;
      if (search != null) _search = search;
    }

    state = state.copyWith(loading: true, clearError: true);
    try {
      final page = await ref.read(apiProvider).catalog(
            cursor: reset ? null : state.cursor,
            search: _search,
            country: _country,
          );
      state = CatalogState(
        items: [...state.items, ...page.items],
        cursor: page.cursor,
        done: page.cursor == null,
        loading: false,
        countries: page.countries.isNotEmpty ? page.countries : state.countries,
      );
    } catch (e) {
      state = state.copyWith(loading: false, error: friendlyError(e));
    }
  }
}

final pagerProvider =
    NotifierProvider<CatalogPager, CatalogState>(CatalogPager.new);
