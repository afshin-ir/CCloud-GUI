import 'package:flutter/material.dart';

enum AppScreen { movies, series, search, countries, livetv, favorites }

extension AppScreenExtension on AppScreen {
  String get route {
    switch (this) {
      case AppScreen.movies:
        return '/movies';
      case AppScreen.series:
        return '/series';
      case AppScreen.search:
        return '/search';
      case AppScreen.favorites:
        return '/favorites';
      case AppScreen.countries:
        return '/countries';
      case AppScreen.livetv:
        return '/livetv';
    }
  }

  String get title {
    switch (this) {
      case AppScreen.movies:
        return 'فیلم‌ها';
      case AppScreen.series:
        return 'سریال‌ها';
      case AppScreen.search:
        return 'جست‌وجو';
      case AppScreen.favorites:
        return 'علاقه‌مندی‌ها';
      case AppScreen.countries:
        return 'کشورها';
      case AppScreen.livetv:
        return 'تلویزیون زنده';
    }
  }

  IconData get icon {
    switch (this) {
      case AppScreen.movies:
        return Icons.movie;
      case AppScreen.series:
        return Icons.tv;
      case AppScreen.search:
        return Icons.search;
      case AppScreen.favorites:
        return Icons.favorite;
      case AppScreen.countries:
        return Icons.flag;
      case AppScreen.livetv:
        return Icons.live_tv;
    }
  }

  bool get showInSidebar {
    return true;
  }
}
