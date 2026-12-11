import 'package:intl/intl.dart';

/// Model artikel (dipakai lintas layer sebagai entity sederhana).
///
/// Parsing dilakukan manual agar tidak bergantung pada build_runner.
class NewsModel {
  NewsModel({
    this.id,
    required this.title,
    required this.description,
    required this.url,
    this.urlToImage,
    required this.publishedAt,
    required this.content,
    this.source,
    this.author,
  });

  final int? id;
  final String title;
  final String description;
  final String url;
  final String? urlToImage;
  final DateTime publishedAt;
  final String content;
  final String? source;
  final String? author;

  factory NewsModel.fromJson(Map<String, dynamic> json) {
    final authors = json['authors'] as List<dynamic>? ?? const <dynamic>[];
    final firstAuthor = authors.isEmpty ? null : authors.first;
    final authorName = firstAuthor is Map
        ? firstAuthor['name'] as String?
        : json['author'] as String?;

    return NewsModel(
      id: json['id'] as int?,
      title: (json['title'] as String?)?.trim().isNotEmpty == true
          ? json['title'] as String
          : 'Tanpa judul',
      description: _clean(
        (json['summary'] as String?) ??
            (json['description'] as String?) ??
            '',
      ),
      url: (json['url'] as String?) ?? '',
      urlToImage: _nullableString(json['image_url'] ?? json['urlToImage']),
      publishedAt: _parseDate(json['published_at'] ?? json['publishedAt']),
      content: _clean(
        (json['content'] as String?) ??
            (json['summary'] as String?) ??
            (json['description'] as String?) ??
            '',
      ),
      source: _nullableString(json['news_site'] ?? json['source']),
      author: _nullableString(authorName),
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'title': title,
        'summary': description,
        'url': url,
        'image_url': urlToImage,
        'published_at': publishedAt.toIso8601String(),
        'content': content,
        'news_site': source,
        'author': author,
      };

  static String _clean(String value) {
    var result = value.replaceAll('\r', '').trim();
    // Spaceflight API sering menyisipkan footer "The post ... appeared first".
    final footer = result.indexOf('\nThe post ');
    if (footer != -1) {
      result = result.substring(0, footer).trim();
    }
    return result;
  }

  static String? _nullableString(dynamic value) {
    if (value == null) return null;
    final text = value.toString().trim();
    return text.isEmpty ? null : text;
  }

  static DateTime _parseDate(dynamic value) {
    if (value is DateTime) return value;
    if (value is String) {
      final parsed = DateTime.tryParse(value);
      if (parsed != null) return parsed.toLocal();
    }
    return DateTime.now();
  }

  String get formattedDate =>
      DateFormat('d MMM yyyy • HH:mm', 'id_ID').format(publishedAt.toLocal());

  String get initial => title.isEmpty ? '?' : title[0].toUpperCase();

  /// Dua artikel dianggap sama bila URL-nya sama (URL unik di API).
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is NewsModel && runtimeType == other.runtimeType && url == other.url;

  @override
  int get hashCode => url.hashCode;

  @override
  String toString() => 'NewsModel(title: $title, source: $source)';
}
