/// Kelas-kelas error khusus domain berita.
///
/// Provider menangkap [NewsException] untuk menampilkan pesan yang ramah,
/// bukan detail teknis dari HTTP/dart:io.
class NewsException implements Exception {
  const NewsException(this.message, [this.statusCode]);

  final String message;
  final int? statusCode;

  @override
  String toString() => statusCode == null
      ? 'NewsException: $message'
      : 'NewsException: $message ($statusCode)';
}

class NetworkException extends NewsException {
  const NetworkException(super.message);
}

class ServerException extends NewsException {
  const ServerException(super.message, super.statusCode);
}

class ParseException extends NewsException {
  const ParseException(super.message);
}

class CacheException extends NewsException {
  const CacheException(super.message);
}
