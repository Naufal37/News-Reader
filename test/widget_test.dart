import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:news_reader/data/models/news_model.dart';
import 'package:news_reader/main.dart';

import 'fake_news_local_data_source.dart';
import 'fake_news_repository.dart';

Future<void> pumpFrames(WidgetTester tester) async {
  for (var i = 0; i < 12; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

/// Widget test memakai ukuran HP supaya LayoutBuilder memilih ListView,
/// bukan GridView (yang dipakai untuk layar tablet/desktop).
Future<void> usePhoneSize(WidgetTester tester) async {
  await tester.binding.setSurfaceSize(const Size(400, 800));
  addTearDown(() => tester.binding.setSurfaceSize(null));
}

NewsModel sampleArticle() => NewsModel(
      id: 1,
      title: 'Berita Uji Utama',
      description: 'Deskripsi berita uji',
      url: 'https://contoh.com/uji',
      urlToImage: null,
      publishedAt: DateTime(2026, 11, 23, 10),
      content: 'Isi berita uji',
      source: 'NASA',
    );

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id_ID');
  });

  testWidgets('daftar berita tampil setelah provider memuat data', (tester) async {
    await usePhoneSize(tester);
    await tester.pumpWidget(
      NewsApp(
        localDataSource: FakeNewsLocalDataSource(),
        repository: FakeNewsRepository(
          articles: <NewsModel>[sampleArticle()],
        ),
      ),
    );
    await pumpFrames(tester);

    expect(find.byKey(const Key('news_list')), findsOneWidget);
    expect(find.text('Berita Uji Utama'), findsOneWidget);
    // "NASA" muncul dua kali: chip kategori dan sumber pada kartu.
    expect(find.text('NASA'), findsAtLeastNWidgets(1));
  });

  testWidgets('pencarian lokal menyaring daftar berita', (tester) async {
    await usePhoneSize(tester);
    final repository = FakeNewsRepository(
      articles: <NewsModel>[
        sampleArticle(),
        NewsModel(
          id: 2,
          title: 'Topik Berbeda',
          description: 'Deskripsi lain',
          url: 'https://contoh.com/lain',
          publishedAt: DateTime(2026, 11, 22),
          content: 'Isi lain',
          source: 'SpaceX',
        ),
      ],
    );

    await tester.pumpWidget(
      NewsApp(
        localDataSource: FakeNewsLocalDataSource(),
        repository: repository,
      ),
    );
    await pumpFrames(tester);

    await tester.enterText(
      find.byKey(const Key('search_field')),
      'Topik',
    );
    await tester.pump(const Duration(milliseconds: 500));
    await pumpFrames(tester);

    expect(find.text('Topik Berbeda'), findsOneWidget);
    expect(find.text('Berita Uji Utama'), findsNothing);
  });

  testWidgets('bookmark tersimpan dan tampil di halaman bookmark', (tester) async {
    await usePhoneSize(tester);
    await tester.pumpWidget(
      NewsApp(
        localDataSource: FakeNewsLocalDataSource(),
        repository: FakeNewsRepository(
          articles: <NewsModel>[sampleArticle()],
        ),
      ),
    );
    await pumpFrames(tester);

    await tester.tap(find.byKey(const Key('bookmark_1')));
    await pumpFrames(tester);

    await tester.tap(find.byKey(const Key('bookmark_screen_button')));
    await pumpFrames(tester);

    expect(find.text('Bookmark Saya'), findsOneWidget);
    expect(find.byKey(const Key('bookmark_list')), findsOneWidget);
    expect(find.text('Berita Uji Utama'), findsOneWidget);
  });
}
