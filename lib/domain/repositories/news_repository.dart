import '../../data/models/news_model.dart';

/// Kontrak repository (lapisan DOMAIN).
///
/// Presentation tidak pernah mengakses datasource langsung, sehingga sumber
/// data bisa diganti (API/local/fake) tanpa mengubah provider atau UI.
abstract class NewsRepository {
  Future<List<NewsModel>> getTopHeadlines();

  Future<List<NewsModel>> getNewsByCategory(String category);

  /// Pencarian lokal: menyaring artikel yang sedang dimuat.
  Future<List<NewsModel>> searchNews(String query, List<NewsModel> source);

  Future<List<NewsModel>> getCachedArticles();

  Future<void> cacheArticles(List<NewsModel> articles);

  Future<List<NewsModel>> getBookmarks();

  Future<void> toggleBookmark(NewsModel news);
}
