// Application entry point.
// Wires together Provider, routes, and the theme.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/media_provider.dart';
import 'theme/app_theme.dart';

// Screens
import 'screens/home_screen.dart';
import 'screens/media_list_screen.dart';
import 'screens/add_edit_media_screen.dart';
import 'screens/media_detail_screen.dart';
import 'screens/favorites_screen.dart';
import 'screens/statistics_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const TvAndMovieApp());
}

class TvAndMovieApp extends StatelessWidget {
  const TvAndMovieApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => MediaProvider(),
      child: MaterialApp(
        title: 'Movie Info',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        initialRoute: '/',
        routes: {
          '/': (_) => const HomeScreen(),
          '/movies': (_) =>
              const MediaListScreen(mediaType: 'Movie'),
          '/tvshows': (_) =>
              const MediaListScreen(mediaType: 'TV Show'),
          '/add': (_) => const AddEditMediaScreen(),
          '/edit': (_) => const AddEditMediaScreen(),
          '/detail': (_) => const MediaDetailScreen(),
          '/favorites': (_) => const FavoritesScreen(),
          '/statistics': (_) => const StatisticsScreen(),
        },
      ),
    );
  }
}
