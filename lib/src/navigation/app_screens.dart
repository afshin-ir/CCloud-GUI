import 'package:flutter/material.dart';

enum AppScreen { movies, series, latest, countries, favorites }

extension AppScreenExtension on AppScreen {
  String get route {
    switch (this) {
      case AppScreen.movies:
        return '/movies';
      case AppScreen.series:
        return '/series';
      case AppScreen.latest:
        return '/latest';
      case AppScreen.favorites:
        return '/favorites';
      case AppScreen.countries:
        return '/countries';
    }
  }

  String get title {
    switch (this) {
      case AppScreen.movies:
        return 'فیلم‌ها';
      case AppScreen.series:
        return 'سریال‌ها';
      case AppScreen.latest:
        return 'تازه‌ها';
      case AppScreen.favorites:
        return 'علاقه‌مندی‌ها';
      case AppScreen.countries:
        return 'کشورها';
    }
  }

  IconData get icon {
    switch (this) {
      case AppScreen.movies:
        return Icons.movie;
      case AppScreen.series:
        return Icons.tv;
      case AppScreen.latest:
        return Icons.new_releases_outlined;
      case AppScreen.favorites:
        return Icons.favorite;
      case AppScreen.countries:
        return Icons.flag;
    }
  }

  bool get showInSidebar {
    return true;
  }
}
