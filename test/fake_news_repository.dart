import 'package:news_reader/core/exceptions/news_exceptions.dart';
import 'package:news_reader/data/models/news_model.dart';
import 'package:news_reader/domain/repositories/news_repository.dart';

/// Repository palsu untuk unit test — tidak memakai HTTP maupun SharedPreferences.
class FakeNewsRepository implements NewsRepository {
  FakeNewsRepository({
    List<NewsModel>? articles,
    List<NewsModel>? cache,
    this.shouldFail = false,
  })  : _articles = articles ?? <NewsModel>[],
        _cache = cache ?? <NewsModel>[];

  final List<NewsModel> _articles;
  final List<NewsModel> _cache;
  final bool shouldFail;
  final List<NewsModel> _bookmarks = <NewsModel>[];
  String? lastCategory;

  @override
  Future<List<NewsModel>> getTopHeadlines() async => _result('all');

  @override
  Future<List<NewsModel>> getNewsByCategory(String category) async =>
      _result(category);

  Future<List<NewsModel>> _result(String category) async {
    lastCategory = category;
    if (shouldFail) throw const NetworkException('Tidak ada koneksi internet');
    return List<NewsModel>.from(_articles);
  }

  @override
  Future<List<NewsModel>> searchNews(String query, List<NewsModel> source) async {
    final keyword = query.toLowerCase();
    return source
        .where((news) => news.title.toLowerCase().contains(keyword))
        .toList();
  }

  @override
  Future<List<NewsModel>> getCachedArticles() async =>
      List<NewsModel>.from(_cache);

  @override
  Future<void> cacheArticles(List<NewsModel> articles) async {}

  @override
  Future<List<NewsModel>> getBookmarks() async =>
      List<NewsModel>.from(_bookmarks);

  @override
  Future<void> toggleBookmark(NewsModel news) async {
    final exists = _bookmarks.any((item) => item.url == news.url);
    if (exists) {
      _bookmarks.removeWhere((item) => item.url == news.url);
    } else {
      _bookmarks.add(news);
    }
  }
}
