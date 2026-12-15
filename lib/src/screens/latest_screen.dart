import 'package:flutter/material.dart';
import '../models/media_item.dart';
import '../models/media_item.dart' show FilterType;
import '../repositories/movie_repository.dart';
import '../repositories/series_repository.dart';
import '../widgets/media_card.dart';
import 'single_movie_screen.dart';
import 'single_series_screen.dart';

class LatestScreen extends StatefulWidget {
  const LatestScreen({super.key});

  @override
  State<LatestScreen> createState() => _LatestScreenState();
}

class _LatestScreenState extends State<LatestScreen> {
  late Future<(List<MediaItem>, List<MediaItem>)> _latestFuture;

  @override
  void initState() {
    super.initState();
    _latestFuture = _loadLatest();
  }

  Future<(List<MediaItem>, List<MediaItem>)> _loadLatest() async {
    final results = await Future.wait<List<MediaItem>>([
      MovieRepository().getMovies(page: 0, filterType: FilterType.defaultFilter),
      SeriesRepository().getSeries(page: 0, filterType: FilterType.defaultFilter),
    ]);
    return (results[0], results[1]);
  }

  Future<void> _refresh() async {
    final next = _loadLatest();
    setState(() => _latestFuture = next);
    await next;
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14, top: 8),
      child: Text(
        title,
        style: const TextStyle(
          fontFamily: 'Vazirmatn',
          fontSize: 21,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }

  Widget _mediaGrid(List<MediaItem> items, {required bool isMovie}) {
    if (items.isEmpty) {
      return const Padding(
        padding: EdgeInsets.only(bottom: 24),
        child: Text('موردی برای نمایش وجود ندارد.'),
      );
    }
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 220,
        childAspectRatio: 0.68,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      ),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        return MediaCard(
          mediaItem: item,
          isNew: true,
          onTap: () {
            Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => isMovie
                  ? SingleMovieScreen(movie: item)
                  : SingleSeriesScreen(series: item),
            ));
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FutureBuilder<(List<MediaItem>, List<MediaItem>)>(
        future: _latestFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('دریافت فهرست تازه‌ها ناموفق بود.'),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: _refresh,
                    icon: const Icon(Icons.refresh),
                    label: const Text('تلاش دوباره'),
                  ),
                ],
              ),
            );
          }
          final movies = snapshot.data?.$1 ?? const <MediaItem>[];
          final series = snapshot.data?.$2 ?? const <MediaItem>[];
          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'تازه‌ها',
                        style: TextStyle(
                          fontFamily: 'Vazirmatn',
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'به‌روزرسانی',
                      onPressed: _refresh,
                      icon: const Icon(Icons.refresh),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _sectionTitle('فیلم‌های تازه'),
                _mediaGrid(movies, isMovie: true),
                const SizedBox(height: 24),
                _sectionTitle('سریال‌های تازه'),
                _mediaGrid(series, isMovie: false),
              ],
            ),
          );
        },
      ),
    );
  }
}
