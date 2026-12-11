import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/models/news_model.dart';
import '../providers/news_provider.dart';
import '../providers/theme_provider.dart';
import '../widgets/category_chips.dart';
import '../widgets/news_item.dart';
import 'bookmark_screen.dart';
import 'news_detail_screen.dart';

/// STATEFUL WIDGET — perlu TextEditingController dan timer debounce search.
class NewsListScreen extends StatefulWidget {
  const NewsListScreen({super.key});

  @override
  State<NewsListScreen> createState() => _NewsListScreenState();
}

class _NewsListScreenState extends State<NewsListScreen> {
  final _searchController = TextEditingController();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<NewsProvider>().initialize();
      context.read<ThemeProvider>().load();
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      if (!mounted) return;
      final provider = context.read<NewsProvider>();
      final keyword = value.trim();
      if (keyword.isEmpty) {
        provider.resetSearch();
      } else if (keyword.length >= 3) {
        provider.searchNews(keyword);
      }
    });
  }

  void _openDetail(NewsModel news) {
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
        title: const Text('News Reader'),
        actions: [
          Selector<ThemeProvider, bool>(
            selector: (_, provider) => provider.isDark,
            builder: (context, isDark, _) => IconButton(
              key: const Key('theme_toggle'),
              tooltip: isDark ? 'Tema terang' : 'Tema gelap',
              icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
              onPressed: () => context.read<ThemeProvider>().toggle(),
            ),
          ),
          Selector<NewsProvider, int>(
            selector: (_, provider) => provider.bookmarks.length,
            builder: (context, count, _) => Stack(
              alignment: Alignment.center,
              children: [
                IconButton(
                  key: const Key('bookmark_screen_button'),
                  tooltip: 'Bookmark',
                  icon: const Icon(Icons.bookmark_border),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => const BookmarkScreen(),
                    ),
                  ),
                ),
                if (count > 0)
                  Positioned(
                    right: 6,
                    top: 6,
                    child: CircleAvatar(
                      radius: 9,
                      backgroundColor: Theme.of(context).colorScheme.primary,
                      child: Text(
                        '$count',
                        style: const TextStyle(
                          fontSize: 10,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: TextField(
                key: const Key('search_field'),
                controller: _searchController,
                onChanged: _onSearchChanged,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: 'Cari berita (min. 3 huruf)...',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: IconButton(
                    key: const Key('clear_search'),
                    icon: const Icon(Icons.close),
                    tooltip: 'Hapus pencarian',
                    onPressed: () {
                      _searchController.clear();
                      context.read<NewsProvider>().resetSearch();
                    },
                  ),
                ),
              ),
            ),
            const CategoryChips(),
            const SizedBox(height: 4),
            Consumer<NewsProvider>(
              builder: (context, provider, _) {
                if (!provider.isOffline) return const SizedBox.shrink();
                return Container(
                  width: double.infinity,
                  color: Colors.amber.shade100,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: Text(
                    'Sedang offline — menampilkan berita tersimpan.',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.brown.shade800,
                    ),
                  ),
                );
              },
            ),
            Expanded(child: _buildContent()),
          ],
        ),
      ),
    );
  }

  Widget _buildContent() {
    return Consumer<NewsProvider>(
      builder: (context, provider, _) {
        if (provider.isLoading && provider.news.isEmpty) {
          return const Center(
            key: Key('loading_indicator'),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 16),
                Text('Memuat berita terbaru...'),
              ],
            ),
          );
        }

        if (provider.hasError && provider.news.isEmpty) {
          return Center(
            key: const Key('error_state'),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.wifi_off_rounded,
                    size: 64,
                    color: Theme.of(context).colorScheme.error,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    provider.errorMessage,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 15),
                  ),
                  const SizedBox(height: 20),
                  FilledButton.icon(
                    key: const Key('retry_button'),
                    onPressed: provider.refresh,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Coba lagi'),
                  ),
                ],
              ),
            ),
          );
        }

        if (provider.news.isEmpty) {
          return Center(
            key: const Key('empty_state'),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.search_off, size: 64, color: Colors.grey),
                const SizedBox(height: 16),
                Text(
                  provider.isSearching
                      ? 'Tidak ada hasil untuk "${provider.searchQuery}"'
                      : 'Belum ada berita',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 16, color: Colors.grey),
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          key: const Key('news_refresh'),
          onRefresh: provider.refresh,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= 720;
              if (!isWide) {
                return ListView.builder(
                  key: const Key('news_list'),
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.only(bottom: 24),
                  itemCount: provider.news.length,
                  itemBuilder: (context, index) {
                    final news = provider.news[index];
                    return NewsItem(
                      news: news,
                      isBookmarked: provider.isBookmarked(news),
                      onTap: () => _openDetail(news),
                      onBookmark: () => provider.toggleBookmark(news),
                    );
                  },
                );
              }

              final columns = constraints.maxWidth >= 1100 ? 3 : 2;
              return GridView.builder(
                key: const Key('news_grid'),
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(12),
                itemCount: provider.news.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: columns,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  childAspectRatio: 0.78,
                ),
                itemBuilder: (context, index) {
                  final news = provider.news[index];
                  return NewsItem(
                    news: news,
                    isBookmarked: provider.isBookmarked(news),
                    onTap: () => _openDetail(news),
                    onBookmark: () => provider.toggleBookmark(news),
                  );
                },
              );
            },
          ),
        );
      },
    );
  }
}
