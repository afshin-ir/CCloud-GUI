import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:window_manager/window_manager.dart';
import 'src/navigation/app_router.dart';
import 'src/utils/theme_manager.dart';
import 'package:provider/provider.dart';
import 'src/providers/movie_provider.dart';
import 'src/providers/genre_provider.dart';
import 'src/providers/series_provider.dart';
import 'src/providers/seasons_provider.dart';
import 'src/providers/search_provider.dart';
import 'src/providers/countries_provider.dart';
import 'src/providers/tv_provider.dart';
import 'package:media_kit/media_kit.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await windowManager.ensureInitialized();
  // Initialize media_kit
  MediaKit.ensureInitialized();
  
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeManager()),
        ChangeNotifierProvider(create: (_) => MovieProvider()),
        ChangeNotifierProvider(create: (_) => GenreProvider()),
        ChangeNotifierProvider(create: (_) => SeriesProvider()),
        ChangeNotifierProvider(create: (_) => SeasonsProvider()),
        ChangeNotifierProvider(create: (_) => SearchProvider()),
        ChangeNotifierProvider(create: (_) => CountriesProvider()),
        ChangeNotifierProvider(create: (_) => CountryMediaProvider()),
        ChangeNotifierProvider(create: (_) => TvProvider()),
      ],
      child: const CCloud(),
    ),
  );

  await windowManager.waitUntilReadyToShow(
    const WindowOptions(title: 'سینِمای شخصی'),
    () async {
      await windowManager.maximize();
      await windowManager.show();
      await windowManager.focus();
    },
  );
}

class CCloud extends StatelessWidget {
  const CCloud({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'سینِمای شخصی',
      locale: const Locale('fa', 'IR'),
      supportedLocales: const [Locale('fa', 'IR'), Locale('en', 'US')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: Provider.of<ThemeManager>(context).lightTheme,
      darkTheme: Provider.of<ThemeManager>(context).darkTheme,
      themeMode: Provider.of<ThemeManager>(context).themeMode,
      routerConfig: appRouter,
      builder: (context, child) {
        return Directionality(textDirection: TextDirection.rtl, child: child!);
      },
    );
  }
}
