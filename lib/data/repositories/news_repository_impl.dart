import '../../domain/repositories/news_repository.dart';
import '../datasources/news_local_data_source.dart';
import '../datasources/news_remote_data_source.dart';
import '../models/news_model.dart';

/// Implementasi repository: menggabungkan datasource remote dan lokal.
class NewsRepositoryImpl implements NewsRepository {
  const NewsRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  final NewsRemoteDataSource remoteDataSource;
  final NewsLocalDataSource localDataSource;

  @override
  Future<List<NewsModel>> getTopHeadlines() =>
      remoteDataSource.fetchArticles(category: 'all');

  @override
  Future<List<NewsModel>> getNewsByCategory(String category) =>
      remoteDataSource.fetchArticles(category: category);

  @override
  Future<List<NewsModel>> searchNews(String query, List<NewsModel> source) async {
    final keyword = query.trim().toLowerCase();
    if (keyword.isEmpty) return source;

    return source.where((news) {
      return news.title.toLowerCase().contains(keyword) ||
          news.description.toLowerCase().contains(keyword) ||
          (news.source ?? '').toLowerCase().contains(keyword) ||
          (news.author ?? '').toLowerCase().contains(keyword);
    }).toList();
  }

  @override
  Future<List<NewsModel>> getCachedArticles() =>
      localDataSource.readCachedArticles();

  @override
  Future<void> cacheArticles(List<NewsModel> articles) =>
      localDataSource.cacheArticles(articles);

  @override
  Future<List<NewsModel>> getBookmarks() => localDataSource.readBookmarks();

  @override
  Future<void> toggleBookmark(NewsModel news) async {
    final bookmarks = await localDataSource.readBookmarks();
    final updated = List<NewsModel>.from(bookmarks);

    final exists = updated.any((item) => item.url == news.url);
    if (exists) {
      updated.removeWhere((item) => item.url == news.url);
    } else {
      updated.insert(0, news);
    }

    await localDataSource.writeBookmarks(updated);
  }
}
