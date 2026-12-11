import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../data/models/news_model.dart';

/// STATELESS WIDGET — kartu artikel, dipakai di daftar, bookmark, dan grid.
class NewsItem extends StatelessWidget {
  const NewsItem({
    super.key,
    required this.news,
    required this.isBookmarked,
    required this.onTap,
    required this.onBookmark,
  });

  final NewsModel news;
  final bool isBookmarked;
  final VoidCallback onTap;
  final VoidCallback onBookmark;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final tag = 'news-image-${news.id ?? news.url.hashCode}';

    return Card(
      key: Key('news_item_${news.id ?? news.url.hashCode}'),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildImage(colors, tag),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Hero(
                    tag: 'news-title-$tag',
                    child: Material(
                      color: Colors.transparent,
                      child: Text(
                        news.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          height: 1.3,
                        ),
                      ),
                    ),
                  ),
                  if (news.description.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      news.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        color: colors.onSurfaceVariant,
                        height: 1.4,
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 13,
                        backgroundColor: colors.primaryContainer,
                        child: Text(
                          news.initial,
                          style: TextStyle(
                            fontSize: 11,
                            color: colors.onPrimaryContainer,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              news.source ?? 'Sumber tidak diketahui',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              news.formattedDate,
                              style: TextStyle(
                                fontSize: 11,
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        key: Key('bookmark_${news.id ?? news.url.hashCode}'),
                        tooltip:
                            isBookmarked ? 'Hapus bookmark' : 'Simpan bookmark',
                        icon: Icon(
                          isBookmarked
                              ? Icons.bookmark
                              : Icons.bookmark_border,
                          color: isBookmarked ? colors.primary : null,
                        ),
                        onPressed: onBookmark,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImage(ColorScheme colors, String tag) {
    final url = news.urlToImage;
    if (url == null || url.isEmpty) {
      return Container(
        height: 150,
        color: colors.surfaceContainerHighest,
        child: Icon(
          Icons.article_outlined,
          size: 56,
          color: colors.onSurfaceVariant,
        ),
      );
    }

    return Hero(
      tag: tag,
      child: CachedNetworkImage(
        imageUrl: url,
        height: 150,
        width: double.infinity,
        fit: BoxFit.cover,
        placeholder: (_, _) => Container(
          height: 150,
          color: colors.surfaceContainerHighest,
          child: Center(
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: colors.primary,
            ),
          ),
        ),
        errorWidget: (_, _, _) => Container(
          height: 150,
          color: colors.surfaceContainerHighest,
          child: Icon(
            Icons.broken_image_outlined,
            size: 48,
            color: colors.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}
