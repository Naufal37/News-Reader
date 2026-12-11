import 'package:flutter/foundation.dart';

import '../../data/datasources/news_local_data_source.dart';

/// ViewModel untuk tema terang/gelap (bonus dark mode).
class ThemeProvider with ChangeNotifier {
  ThemeProvider(this._localDataSource);

  final NewsLocalDataSource _localDataSource;

  bool _isDark = false;
  bool _disposed = false;

  bool get isDark => _isDark;

  Future<void> load() async {
    try {
      _isDark = await _localDataSource.readDarkMode();
    } catch (_) {
      _isDark = false;
    }
    _notify();
  }

  Future<void> toggle() async {
    _isDark = !_isDark;
    _notify();
    try {
      await _localDataSource.writeDarkMode(_isDark);
    } catch (_) {
      // Preferensi gagal disimpan, tapi tema tetap berubah di sesi ini.
    }
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
