import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:news_reader/data/models/news_model.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id_ID');
  });

  test('fromJson membaca authors, image, dan summary dengan benar', () {
    final news = NewsModel.fromJson(<String, dynamic>{
      'id': 123,
      'title': 'Artikel Uji',
      'summary': 'Ringkasan artikel.\nThe post Artikel Uji appeared first on Contoh.',
      'url': 'https://contoh.com/artikel',
      'image_url': 'https://contoh.com/gambar.png',
      'published_at': '2026-11-23T10:30:00Z',
      'news_site': 'NASA',
      'authors': <dynamic>[<String, dynamic>{'name': 'A. Penulis'}],
    });

    expect(news.id, 123);
    expect(news.title, 'Artikel Uji');
    expect(news.description, 'Ringkasan artikel.');
    expect(news.urlToImage, 'https://contoh.com/gambar.png');
    expect(news.source, 'NASA');
    expect(news.author, 'A. Penulis');
    expect(news.publishedAt.year, 2026);
    expect(news.formattedDate, contains('2026'));
  });

  test('toJson dan fromJson bersifat simetris', () {
    final original = NewsModel(
      id: 7,
      title: 'Judul',
      description: 'Deskripsi',
      url: 'https://contoh.com/7',
      urlToImage: null,
      publishedAt: DateTime(2026, 11, 23, 8, 15),
      content: 'Isi',
      source: 'SpaceX',
      author: 'Penulis',
    );

    final restored = NewsModel.fromJson(original.toJson());

    expect(restored.id, 7);
    expect(restored.title, 'Judul');
    expect(restored.description, 'Deskripsi');
    expect(restored.source, 'SpaceX');
    expect(restored.publishedAt, original.publishedAt);
  });

  test('artikel dengan URL sama dianggap sama', () {
    final a = NewsModel(
      title: 'A',
      description: '',
      url: 'https://contoh.com/sama',
      publishedAt: DateTime(2026),
      content: '',
    );
    final b = NewsModel(
      title: 'B',
      description: '',
      url: 'https://contoh.com/sama',
      publishedAt: DateTime(2025),
      content: '',
    );

    expect(a, b);
    expect({a, b}.length, 1);
  });
}
