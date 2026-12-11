import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../../core/constants/api_constants.dart';
import '../../core/exceptions/news_exceptions.dart';
import '../models/news_model.dart';

/// Lapisan DATA: satu-satunya tempat yang melakukan request HTTP.
class NewsRemoteDataSource {
  NewsRemoteDataSource({required this.client});

  final http.Client client;

  /// Mengambil artikel terbaru. [category] diterjemahkan ke query API oleh
  /// [AppConstants.queryFor].
  Future<List<NewsModel>> fetchArticles({
    String category = 'all',
    int limit = ApiConstants.pageSize,
  }) async {
    final queryParameters = <String, String>{
      'limit': '$limit',
      'ordering': '-published_at',
      ...AppConstants.queryFor(category),
    };

    final uri = Uri.https(
      'api.spaceflightnewsapi.net',
      '${ApiConstants.articlesPath}/',
      queryParameters,
    );

    late final http.Response response;
    try {
      response = await client.get(uri).timeout(ApiConstants.timeout);
    } on SocketException {
      throw const NetworkException(
        'Tidak ada koneksi internet. Periksa jaringan lalu coba lagi.',
      );
    } on TimeoutException {
      throw const NetworkException(
        'Server terlalu lama merespons. Silakan coba lagi.',
      );
    } on http.ClientException {
      throw const NetworkException('Gagal terhubung ke server berita.');
    }

    if (response.statusCode != 200) {
      throw ServerException(
        'Server berita mengembalikan error.',
        response.statusCode,
      );
    }

    try {
      final decoded = jsonDecode(response.body) as Map<String, dynamic>;
      final results = decoded['results'] as List<dynamic>? ?? const <dynamic>[];
      return results
          .whereType<Map>()
          .map((item) => NewsModel.fromJson(Map<String, dynamic>.from(item)))
          .toList();
    } on FormatException {
      throw const ParseException('Respons server tidak dapat dibaca.');
    } on TypeError {
      throw const ParseException('Format data berita tidak sesuai.');
    }
  }
}
