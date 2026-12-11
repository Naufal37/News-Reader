/// Konstanta API dan konfigurasi aplikasi.
class ApiConstants {
  ApiConstants._();

  /// Spaceflight News API v4 — publik, tidak memerlukan API key.
  /// Dipilih setelah endpoint Inshorts yang disarankan tutorial mengembalikan
  /// HTTP 402 (Payment Required) saat diuji.
  static const String baseUrl = 'https://api.spaceflightnewsapi.net/v4';
  static const String articlesPath = '/articles';

  static const Duration timeout = Duration(seconds: 15);
  static const int pageSize = 20;

  /// Endpoint lama, dicatat untuk dokumentasi kendala.
  static const String legacyInshortsUrl = 'https://inshortsapi.vercel.app';
}

class AppConstants {
  AppConstants._();

  static const String appName = 'News Reader';

  /// Kategori yang tersedia sebagai chip filter.
  static const List<String> categories = <String>[
    'all',
    'nasa',
    'spacex',
    'science',
    'technology',
    'business',
    'launch',
    'moon',
    'mars',
  ];

  static const Map<String, String> categoryLabels = <String, String>{
    'all': 'Semua',
    'nasa': 'NASA',
    'spacex': 'SpaceX',
    'science': 'Sains',
    'technology': 'Teknologi',
    'business': 'Bisnis',
    'launch': 'Peluncuran',
    'moon': 'Bulan',
    'mars': 'Mars',
  };

  static String labelFor(String category) =>
      categoryLabels[category] ?? category.toUpperCase();

  /// Menerjemahkan kategori UI menjadi query parameter API.
  static Map<String, String> queryFor(String category) {
    switch (category) {
      case 'nasa':
        return const <String, String>{'news_site': 'NASA'};
      case 'spacex':
        return const <String, String>{'news_site': 'SpaceX'};
      case 'all':
        return const <String, String>{};
      default:
        return <String, String>{'search': category};
    }
  }
}
