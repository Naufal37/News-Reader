import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../../core/constants/api_constants.dart';
import '../../core/exceptions/news_exceptions.dart';
import '../models/news_model.dart';

/// Lapisan DATA: satu-satunya tempat yang melakukan request HTTP.
class NewsRemoteDataSource {
  NewsRemoteDataSource({required this.client});

  final http.Client client;

  /// Header eksplisit supaya server/CDN tahu ini klien JSON, bukan browser.
  static const Map<String, String> _headers = <String, String>{
    'Accept': 'application/json',
    'Accept-Language': 'id-ID,id;q=0.9,en;q=0.8',
    'User-Agent': 'NewsReader/1.0 (Flutter; Android)',
  };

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
      '/v4${ApiConstants.articlesPath}/',
      queryParameters,
    );

    late final http.Response response;
    try {
      response = await client
          .get(uri, headers: _headers)
          .timeout(ApiConstants.timeout);
    } on SocketException {
      throw const NetworkException(
        'Tidak ada koneksi internet. Periksa jaringan lalu coba lagi.',
      );
    } on TimeoutException {
      throw const NetworkException(
        'Server terlalu lama merespons. Silakan coba lagi.',
      );
    } on http.ClientException catch (error) {
      _log('ClientException: $error');
      throw const NetworkException('Gagal terhubung ke server berita.');
    }

    _log('GET $uri -> HTTP ${response.statusCode}');

    if (response.statusCode != 200) {
      _log('Body (${response.body.length} byte): ${_preview(response.body)}');
      throw ServerException(
        _messageForStatus(response.statusCode),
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

  /// Pesan ramah + kode HTTP supaya masalah jaringan mudah didiagnosis.
  static String _messageForStatus(int statusCode) {
    switch (statusCode) {
      case 403:
        return 'Akses ke server berita diblokir (HTTP 403). '
            'Coba WiFi/jaringan lain atau VPN.';
      case 404:
        return 'Alamat server berita tidak ditemukan (HTTP 404).';
      case 429:
        return 'Server berita sedang membatasi permintaan (HTTP 429). '
            'Tunggu sebentar lalu coba lagi.';
      default:
        if (statusCode >= 500) {
          return 'Server berita sedang bermasalah (HTTP $statusCode). '
              'Coba lagi nanti.';
        }
        return 'Server berita mengembalikan error (HTTP $statusCode).';
    }
  }

  static void _log(String message) {
    if (kDebugMode) {
      debugPrint('[NewsRemoteDataSource] $message');
    }
  }

  static String _preview(String body) {
    const maxLength = 300;
    if (body.length <= maxLength) return body;
    return '${body.substring(0, maxLength)}...';
  }
}
