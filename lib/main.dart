import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/constants/api_constants.dart';
import 'data/datasources/news_local_data_source.dart';
import 'data/datasources/news_remote_data_source.dart';
import 'data/repositories/news_repository_impl.dart';
import 'domain/repositories/news_repository.dart';
import 'presentation/providers/news_provider.dart';
import 'presentation/providers/theme_provider.dart';
import 'presentation/screens/news_list_screen.dart';
import 'presentation/themes/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID');

  final preferences = await SharedPreferences.getInstance();
  final localDataSource = SharedPreferencesNewsLocalDataSource(preferences);
  final remoteDataSource = NewsRemoteDataSource(client: http.Client());
  final repository = NewsRepositoryImpl(
    remoteDataSource: remoteDataSource,
    localDataSource: localDataSource,
  );

  runApp(
    NewsApp(
      localDataSource: localDataSource,
      repository: repository,
    ),
  );
}

/// STATELESS WIDGET — merakit dependency injection, tema, dan halaman awal.
class NewsApp extends StatelessWidget {
  const NewsApp({
    super.key,
    required this.localDataSource,
    required this.repository,
  });

  final NewsLocalDataSource localDataSource;
  final NewsRepository repository;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<NewsLocalDataSource>.value(value: localDataSource),
        ChangeNotifierProvider<ThemeProvider>(
          create: (_) => ThemeProvider(localDataSource)..load(),
        ),
        ChangeNotifierProvider<NewsProvider>(
          create: (_) => NewsProvider(repository: repository),
        ),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, _) {
          return MaterialApp(
            title: AppConstants.appName,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            themeMode: themeProvider.isDark ? ThemeMode.dark : ThemeMode.light,
            home: const NewsListScreen(),
          );
        },
      ),
    );
  }
}
