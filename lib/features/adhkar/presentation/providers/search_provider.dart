import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../app/theme/theme_provider.dart';
import '../../data/datasources/isar_database.dart';
import '../../data/models/category_model.dart';
import '../../data/models/dhikr_model.dart';

const String _kRecentSearchesKey = 'adhkar_pro_recent_searches';

final RegExp _kArabicDiacritics =
    RegExp(r'[\u0617-\u061A\u064B-\u0652\u0653-\u065F\u0670\u06D6-\u06ED]');

/// Strips Arabic diacritics and normalizes alef/ya/ta-marbuta forms for search.
String normalizeArabicQuery(String input) {
  return input
      .replaceAll(_kArabicDiacritics, '')
      .replaceAll(RegExp('[أإآٱ]'), 'ا')
      .replaceAll('ة', 'ه')
      .replaceAll('ى', 'ي')
      .replaceAll(RegExp('[﴿﴾]'), '')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim()
      .toLowerCase();
}

/// Pair holding a matched [DhikrModel] and its resolved [CategoryModel].
@immutable
class SearchResultItem {
  /// Creates a [SearchResultItem].
  const SearchResultItem({
    required this.dhikr,
    this.category,
  });

  /// Matched dhikr entry.
  final DhikrModel dhikr;

  /// Parent category metadata if found.
  final CategoryModel? category;
}

/// Current search state including query, results, loading flag, and history.
@immutable
class SearchState {
  /// Creates a [SearchState].
  const SearchState({
    this.query = '',
    this.results = const <SearchResultItem>[],
    this.isSearching = false,
    this.recentSearches = const <String>[],
  });

  /// Raw search input entered by the user.
  final String query;

  /// Matching results returned after normalization and filtering.
  final List<SearchResultItem> results;

  /// Whether a debounced query is currently executing.
  final bool isSearching;

  /// Persisted recent search queries ordered newest-first.
  final List<String> recentSearches;

  /// Returns a copy with overridden fields.
  SearchState copyWith({
    String? query,
    List<SearchResultItem>? results,
    bool? isSearching,
    List<String>? recentSearches,
  }) {
    return SearchState(
      query: query ?? this.query,
      results: results ?? this.results,
      isSearching: isSearching ?? this.isSearching,
      recentSearches: recentSearches ?? this.recentSearches,
    );
  }
}

/// Handles 300ms-debounced local search across all adhkar and categories.
class SearchController extends StateNotifier<SearchState> {
  /// Creates a [SearchController] backed by [SharedPreferences].
  SearchController(this._prefs)
      : super(
          SearchState(
            recentSearches:
                _prefs.getStringList(_kRecentSearchesKey) ?? const <String>[],
          ),
        );

  final SharedPreferences _prefs;
  Timer? _debounce;

  /// Updates the search query with a 300ms debounce window.
  void onQueryChanged(String value) {
    _debounce?.cancel();
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      state = state.copyWith(
        query: '',
        results: const <SearchResultItem>[],
        isSearching: false,
      );
      return;
    }

    state = state.copyWith(query: value, isSearching: true);
    _debounce = Timer(const Duration(milliseconds: 300), () {
      _executeSearch(trimmed);
    });
  }

  /// Runs an immediate search and records [value] in recent searches.
  Future<void> submitQuery(String value) async {
    _debounce?.cancel();
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      return;
    }
    state = state.copyWith(query: trimmed, isSearching: true);
    await _saveRecent(trimmed);
    await _executeSearch(trimmed);
  }

  Future<void> _executeSearch(String rawQuery) async {
    final normalized = normalizeArabicQuery(rawQuery);
    if (normalized.isEmpty) {
      state = state.copyWith(
        results: const <SearchResultItem>[],
        isSearching: false,
      );
      return;
    }

    final db = IsarDatabase.instance;
    final categories = await db.categoryModels.where().findAll();
    final categoryMap = <String, CategoryModel>{
      for (final cat in categories) cat.slug: cat,
    };
    final allDhikrs = await db.dhikrModels.where().findAll();

    final matches = <SearchResultItem>[];
    for (final dhikr in allDhikrs) {
      final cat = categoryMap[dhikr.categorySlug];
      final haystack = <String?>[
        dhikr.arabicText,
        dhikr.transliteration,
        dhikr.reference,
        cat?.nameAr,
      ];
      final matched = haystack.any(
        (field) => field != null && normalizeArabicQuery(field).contains(normalized),
      );
      if (matched) {
        matches.add(SearchResultItem(dhikr: dhikr, category: cat));
      }
    }

    state = state.copyWith(results: matches, isSearching: false);
  }

  Future<void> _saveRecent(String query) async {
    final next = <String>[
      query,
      ...state.recentSearches.where((item) => item != query),
    ].take(6).toList(growable: false);
    state = state.copyWith(recentSearches: next);
    await _prefs.setStringList(_kRecentSearchesKey, next);
  }

  /// Removes all persisted recent search terms.
  Future<void> clearRecent() async {
    state = state.copyWith(recentSearches: const <String>[]);
    await _prefs.remove(_kRecentSearchesKey);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }
}

/// Exposes [SearchController] and its [SearchState].
final searchControllerProvider =
    StateNotifierProvider.autoDispose<SearchController, SearchState>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return SearchController(prefs);
});
