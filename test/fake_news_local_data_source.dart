import 'package:news_reader/data/datasources/news_local_data_source.dart';
import 'package:news_reader/data/models/news_model.dart';

/// SharedPreferences palsu berbasis memori untuk widget test.
class FakeNewsLocalDataSource implements NewsLocalDataSource {
  List<NewsModel> _cached = <NewsModel>[];
  List<NewsModel> _bookmarks = <NewsModel>[];
  bool _dark = false;

  @override
  Future<List<NewsModel>> readCachedArticles() async =>
      List<NewsModel>.from(_cached);

  @override
  Future<void> cacheArticles(List<NewsModel> articles) async {
    _cached = List<NewsModel>.from(articles);
  }

  @override
  Future<List<NewsModel>> readBookmarks() async =>
      List<NewsModel>.from(_bookmarks);

  @override
  Future<void> writeBookmarks(List<NewsModel> bookmarks) async {
    _bookmarks = List<NewsModel>.from(bookmarks);
  }

  @override
  Future<bool> readDarkMode() async => _dark;

  @override
  Future<void> writeDarkMode(bool enabled) async => _dark = enabled;
}
