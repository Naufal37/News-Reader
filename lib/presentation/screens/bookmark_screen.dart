import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/models/news_model.dart';
import '../providers/news_provider.dart';
import '../widgets/news_item.dart';
import 'news_detail_screen.dart';

/// Halaman daftar artikel yang disimpan (persisten via SharedPreferences).
class BookmarkScreen extends StatelessWidget {
  const BookmarkScreen({super.key});

  void _openDetail(BuildContext context, NewsModel news) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => NewsDetailScreen(news: news),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Bookmark Saya'),
        actions: [
          Selector<NewsProvider, int>(
            selector: (_, provider) => provider.bookmarks.length,
            builder: (context, count, _) =>
                Padding(
                  padding: const EdgeInsets.only(right: 16),
                  child: Center(child: Text('$count artikel')),
                ),
          ),
        ],
      ),
      body: Selector<NewsProvider, List<NewsModel>>(
        selector: (_, provider) => provider.bookmarks,
        builder: (context, bookmarks, _) {
          if (bookmarks.isEmpty) {
            return const Center(
              key: Key('bookmark_empty'),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.bookmark_border, size: 72, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    'Belum ada bookmark',
                    style: TextStyle(fontSize: 17, color: Colors.grey),
                  ),
                  SizedBox(height: 8),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 32),
                    child: Text(
                      'Ketuk ikon bookmark pada artikel untuk menyimpannya di sini.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 13, color: Colors.grey),
                    ),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            key: const Key('bookmark_list'),
            padding: const EdgeInsets.only(bottom: 24),
            itemCount: bookmarks.length,
            itemBuilder: (context, index) {
              final news = bookmarks[index];
              return NewsItem(
                news: news,
                isBookmarked: true,
                onTap: () => _openDetail(context, news),
                onBookmark: () =>
                    context.read<NewsProvider>().toggleBookmark(news),
              );
            },
          );
        },
      ),
    );
  }
}
