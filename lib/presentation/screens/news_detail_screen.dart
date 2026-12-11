import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../data/models/news_model.dart';
import '../providers/news_provider.dart';

/// STATELESS WIDGET — seluruh state bookmark berasal dari NewsProvider.
class NewsDetailScreen extends StatelessWidget {
  const NewsDetailScreen({super.key, required this.news});

  final NewsModel news;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final imageTag = 'news-image-${news.id ?? news.url.hashCode}';

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 280,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: _buildHeroImage(colors, imageTag),
            ),
            actions: [
              Selector<NewsProvider, bool>(
                selector: (_, provider) => provider.isBookmarked(news),
                builder: (context, isBookmarked, _) => IconButton(
                  key: const Key('detail_bookmark'),
                  tooltip: isBookmarked ? 'Hapus bookmark' : 'Simpan bookmark',
                  icon: Icon(
                    isBookmarked ? Icons.bookmark : Icons.bookmark_border,
                  ),
                  onPressed: () {
                    final provider = context.read<NewsProvider>();
                    provider.toggleBookmark(news);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          isBookmarked
                              ? 'Bookmark dihapus'
                              : 'Artikel disimpan ke bookmark',
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Hero(
                    tag: 'news-title-$imageTag',
                    child: Material(
                      color: Colors.transparent,
                      child: Text(
                        news.title,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          height: 1.25,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Chip(
                        avatar: const Icon(Icons.source, size: 16),
                        label: Text(news.source ?? 'Sumber tidak diketahui'),
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.schedule,
                            size: 15,
                            color: colors.onSurfaceVariant,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            news.formattedDate,
                            style: TextStyle(
                              fontSize: 13,
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  if (news.author != null) ...[
                    const SizedBox(height: 10),
                    Text(
                      'Oleh ${news.author}',
                      style: TextStyle(
                        fontStyle: FontStyle.italic,
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                  const Divider(height: 32),
                  Text(
                    news.content.isNotEmpty ? news.content : news.description,
                    style: const TextStyle(fontSize: 16, height: 1.65),
                  ),
                  const SizedBox(height: 32),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      key: const Key('open_article'),
                      onPressed: news.url.isEmpty
                          ? null
                          : () => _openArticle(context, news.url),
                      icon: const Icon(Icons.open_in_new),
                      label: const Text('Baca artikel lengkap'),
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroImage(ColorScheme colors, String tag) {
    final url = news.urlToImage;
    if (url == null || url.isEmpty) {
      return Container(
        color: colors.surfaceContainerHighest,
        child: Center(
          child: Icon(
            Icons.article_outlined,
            size: 96,
            color: colors.onSurfaceVariant,
          ),
        ),
      );
    }

    return Hero(
      tag: tag,
      child: CachedNetworkImage(
        imageUrl: url,
        fit: BoxFit.cover,
        width: double.infinity,
        height: 280,
        placeholder: (_, _) => Container(
          color: colors.surfaceContainerHighest,
          child: const Center(child: CircularProgressIndicator()),
        ),
        errorWidget: (_, _, _) => Container(
          color: colors.surfaceContainerHighest,
          child: Icon(
            Icons.broken_image_outlined,
            size: 80,
            color: colors.onSurfaceVariant,
          ),
        ),
      ),
    );
  }

  Future<void> _openArticle(BuildContext context, String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null || !uri.hasScheme) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tautan artikel tidak tersedia')),
      );
      return;
    }

    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        throw const FormatException('Tidak bisa membuka tautan');
      }
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal membuka tautan artikel')),
      );
    }
  }
}
