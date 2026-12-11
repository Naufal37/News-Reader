import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../core/exceptions/news_exceptions.dart';
import '../models/news_model.dart';

/// Abstraksi penyimpanan lokal supaya provider mudah di-test.
abstract class NewsLocalDataSource {
  Future<List<NewsModel>> readCachedArticles();
  Future<void> cacheArticles(List<NewsModel> articles);

  Future<List<NewsModel>> readBookmarks();
  Future<void> writeBookmarks(List<NewsModel> bookmarks);

  Future<bool> readDarkMode();
  Future<void> writeDarkMode(bool enabled);
}

/// Implementasi berbasis SharedPreferences.
///
/// Dipakai untuk bookmark persisten, artikel terakhir (offline reading), dan
/// preferensi tema.
class SharedPreferencesNewsLocalDataSource implements NewsLocalDataSource {
  const SharedPreferencesNewsLocalDataSource(this._preferences);

  static const String cachedArticlesKey = 'news_reader.cached_articles';
  static const String bookmarksKey = 'news_reader.bookmarks';
  static const String darkModeKey = 'news_reader.dark_mode';

  final SharedPreferences _preferences;

  @override
  Future<List<NewsModel>> readCachedArticles() =>
      _readList(cachedArticlesKey);

  @override
  Future<void> cacheArticles(List<NewsModel> articles) =>
      _writeList(cachedArticlesKey, articles);

  @override
  Future<List<NewsModel>> readBookmarks() => _readList(bookmarksKey);

  @override
  Future<void> writeBookmarks(List<NewsModel> bookmarks) =>
      _writeList(bookmarksKey, bookmarks);

  @override
  Future<bool> readDarkMode() async => _preferences.getBool(darkModeKey) ?? false;

  @override
  Future<void> writeDarkMode(bool enabled) =>
      _preferences.setBool(darkModeKey, enabled);

  Future<List<NewsModel>> _readList(String key) async {
    try {
      final raw = _preferences.getStringList(key) ?? const <String>[];
      return raw
          .map((item) => NewsModel.fromJson(
                Map<String, dynamic>.from(jsonDecode(item) as Map),
              ))
          .toList();
    } catch (_) {
      throw CacheException('Data tersimpan tidak dapat dibaca.');
    }
  }

  Future<void> _writeList(String key, List<NewsModel> items) async {
    try {
      final raw = items.map((item) => jsonEncode(item.toJson())).toList();
      await _preferences.setStringList(key, raw);
    } catch (_) {
      throw CacheException('Gagal menyimpan data ke perangkat.');
    }
  }
}
