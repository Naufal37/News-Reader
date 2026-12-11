import 'package:flutter_test/flutter_test.dart';
import 'package:news_reader/data/models/news_model.dart';
import 'package:news_reader/presentation/providers/news_provider.dart';

import 'fake_news_repository.dart';

NewsModel article(String title, {String url = 'https://contoh.com/1'}) {
  return NewsModel(
    title: title,
    description: 'Deskripsi $title',
    url: url,
    publishedAt: DateTime(2026, 11, 23, 10),
    content: 'Isi $title',
    source: 'NASA',
  );
}

void main() {
  group('NewsProvider', () {
    test('state awal benar', () {
      final provider = NewsProvider(repository: FakeNewsRepository());

      expect(provider.news, isEmpty);
      expect(provider.bookmarks, isEmpty);
      expect(provider.isLoading, isFalse);
      expect(provider.hasError, isFalse);
      expect(provider.selectedCategory, 'all');
      expect(provider.isOffline, isFalse);
    });

    test('loadTopHeadlines berhasil mengisi daftar', () async {
      final articles = <NewsModel>[article('Berita A'), article('Berita B')];
      final provider = NewsProvider(
        repository: FakeNewsRepository(articles: articles),
      );

      await provider.loadTopHeadlines();

      expect(provider.news, articles);
      expect(provider.isLoading, isFalse);
      expect(provider.hasError, isFalse);
    });

    test('loadNewsByCategory menyimpan kategori aktif', () async {
      final repository = FakeNewsRepository(articles: <NewsModel>[article('A')]);
      final provider = NewsProvider(repository: repository);

      await provider.loadNewsByCategory('nasa');

      expect(provider.selectedCategory, 'nasa');
      expect(repository.lastCategory, 'nasa');
      expect(provider.news, hasLength(1));
    });

    test('error dan cache kosong menampilkan pesan error', () async {
      final provider = NewsProvider(
        repository: FakeNewsRepository(shouldFail: true),
      );

      await provider.loadTopHeadlines();

      expect(provider.hasError, isTrue);
      expect(provider.errorMessage, contains('koneksi'));
      expect(provider.news, isEmpty);
    });

    test('error dengan cache tersedia memakai mode offline', () async {
      final cached = <NewsModel>[article('Berita tersimpan')];
      final provider = NewsProvider(
        repository: FakeNewsRepository(shouldFail: true, cache: cached),
      );

      await provider.loadTopHeadlines();

      expect(provider.isOffline, isTrue);
      expect(provider.hasError, isFalse);
      expect(provider.news, cached);
    });

    test('pencarian lokal menyaring judul', () async {
      final articles = <NewsModel>[
        article('SpaceX meluncurkan roket', url: 'https://x.com/1'),
        article('NASA menemukan air', url: 'https://x.com/2'),
      ];
      final provider = NewsProvider(
        repository: FakeNewsRepository(articles: articles),
      );
      await provider.loadTopHeadlines();

      await provider.searchNews('nasa');

      expect(provider.news, hasLength(1));
      expect(provider.news.first.title, contains('NASA'));
      expect(provider.isSearching, isTrue);

      provider.resetSearch();
      expect(provider.news, hasLength(2));
      expect(provider.isSearching, isFalse);
    });

    test('toggleBookmark memperbarui daftar bookmark', () async {
      final news = article('Berita favorit');
      final provider = NewsProvider(
        repository: FakeNewsRepository(articles: <NewsModel>[news]),
      );
      await provider.initialize();

      expect(provider.isBookmarked(news), isFalse);

      await provider.toggleBookmark(news);
      expect(provider.isBookmarked(news), isTrue);
      expect(provider.bookmarks, hasLength(1));

      await provider.toggleBookmark(news);
      expect(provider.isBookmarked(news), isFalse);
      expect(provider.bookmarks, isEmpty);
    });
  });
}
