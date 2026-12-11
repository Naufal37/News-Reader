import 'package:flutter/foundation.dart';

import '../../core/exceptions/news_exceptions.dart';
import '../../data/models/news_model.dart';
import '../../domain/repositories/news_repository.dart';

/// ViewModel (MVVM) untuk halaman daftar berita.
///
/// UI hanya membaca getter dan memanggil method — tidak tahu apa pun tentang
/// HTTP maupun SharedPreferences.
class NewsProvider with ChangeNotifier {
  NewsProvider({required this.repository});

  final NewsRepository repository;

  List<NewsModel> _allArticles = <NewsModel>[];
  List<NewsModel> _news = <NewsModel>[];
  List<NewsModel> _bookmarks = <NewsModel>[];

  String _selectedCategory = 'all';
  String _searchQuery = '';
  bool _isLoading = false;
  bool _isSearching = false;
  bool _isOffline = false;
  String _errorMessage = '';

  bool _disposed = false;

  List<NewsModel> get news => _news;
  List<NewsModel> get bookmarks => _bookmarks;
  String get selectedCategory => _selectedCategory;
  String get searchQuery => _searchQuery;
  bool get isLoading => _isLoading;
  bool get isSearching => _isSearching;
  bool get isOffline => _isOffline;
  bool get hasError => _errorMessage.isNotEmpty;
  String get errorMessage => _errorMessage;

  bool isBookmarked(NewsModel news) =>
      _bookmarks.any((item) => item.url == news.url);

  Future<void> initialize() async {
    await Future.wait<void>(<Future<void>>[
      loadTopHeadlines(),
      loadBookmarks(),
    ]);
  }

  Future<void> loadTopHeadlines() => _load(category: 'all', resetSearch: true);

  Future<void> loadNewsByCategory(String category) =>
      _load(category: category, resetSearch: true);

  /// Dipakai RefreshIndicator: memuat ulang kategori aktif.
  Future<void> refresh() => _load(category: _selectedCategory, resetSearch: false);

  Future<void> _load({
    required String category,
    required bool resetSearch,
  }) async {
    _selectedCategory = category;
    if (resetSearch) _searchQuery = '';
    _isSearching = false;
    _isLoading = true;
    _isOffline = false;
    _errorMessage = '';
    _notify();

    try {
      final articles = category == 'all'
          ? await repository.getTopHeadlines()
          : await repository.getNewsByCategory(category);

      _allArticles = articles;
      _news = articles;

      // Cache terbaik-effort: gagal menyimpan tidak boleh menggagalkan UI.
      try {
        await repository.cacheArticles(articles);
      } on NewsException {
        // Diabaikan dengan sengaja; ditulis di README.
      }
    } on NewsException catch (error) {
      await _fallbackToCache(error.message);
    } catch (_) {
      await _fallbackToCache('Terjadi kesalahan tak terduga.');
    } finally {
      _isLoading = false;
      _notify();
    }
  }

  Future<void> _fallbackToCache(String message) async {
    try {
      final cached = await repository.getCachedArticles();
      if (cached.isNotEmpty) {
        _allArticles = cached;
        _news = cached;
        _isOffline = true;
        return;
      }
    } on NewsException {
      // Biarkan pesan error utama yang ditampilkan.
    }
    _errorMessage = message;
  }

  /// Pencarian lokal: tidak melakukan request baru.
  Future<void> searchNews(String query) async {
    _searchQuery = query;
    _isSearching = query.trim().isNotEmpty;

    if (!_isSearching) {
      _news = _allArticles;
    } else {
      try {
        _news = await repository.searchNews(query, _allArticles);
      } on NewsException catch (error) {
        _errorMessage = error.message;
      }
    }
    _notify();
  }

  void resetSearch() {
    _searchQuery = '';
    _isSearching = false;
    _news = _allArticles;
    _notify();
  }

  Future<void> loadBookmarks() async {
    try {
      _bookmarks = await repository.getBookmarks();
    } on NewsException {
      _bookmarks = <NewsModel>[];
    }
    _notify();
  }

  Future<void> toggleBookmark(NewsModel news) async {
    try {
      await repository.toggleBookmark(news);
      await loadBookmarks();
    } on NewsException catch (error) {
      _errorMessage = error.message;
      _notify();
    }
  }

  void clearError() {
    _errorMessage = '';
    _notify();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
