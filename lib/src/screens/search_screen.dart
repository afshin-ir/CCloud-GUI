import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../widgets/media_card.dart';
import '../providers/search_provider.dart';
import '../providers/movie_provider.dart';
import '../providers/series_provider.dart';
import '../models/media_item.dart';
import '../models/poster.dart';
import '../utils/storage_utils.dart';
import '../utils/persian_text.dart';
import '../screens/single_movie_screen.dart';
import '../screens/single_series_screen.dart';

class SearchScreen extends StatefulWidget {
  final bool embedded;

  const SearchScreen({super.key, this.embedded = false});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  TextDirection _searchTextDirection = TextDirection.rtl;
  bool _showSuggestions = false;
  List<MediaItem> _storedSuggestions = [];

  TextDirection _directionFor(String value) {
    for (final rune in value.runes) {
      final character = String.fromCharCode(rune);
      if (RegExp(r'[A-Za-z]').hasMatch(character)) return TextDirection.ltr;
      if (RegExp(r'[\u0600-\u06FF]').hasMatch(character)) return TextDirection.rtl;
    }
    return TextDirection.rtl;
  }

  String _normalizeTitle(String value) {
    return value.trim().toLowerCase()
        .replaceAll('ي', 'ی')
        .replaceAll('ك', 'ک')
        .replaceAll(RegExp(r'\s+'), ' ');
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _focusNode.requestFocus();

      // Ensure the first catalogue pages are available for local suggestions.
      final movieProvider = Provider.of<MovieProvider>(context, listen: false);
      if (movieProvider.movies.isEmpty && !movieProvider.isLoading) {
        movieProvider.loadMovies();
      }
      final seriesProvider = Provider.of<SeriesProvider>(context, listen: false);
      if (seriesProvider.series.isEmpty && !seriesProvider.isLoading) {
        seriesProvider.loadSeries();
      }
    });
    _loadStoredSuggestions();
  }

  Future<void> _loadStoredSuggestions() async {
    final favorites = await StorageUtils.loadFavorites();
    final lastMovie = await StorageUtils.loadMovie();
    final lastSeries = await StorageUtils.loadSeries();
    if (!mounted) return;
    final candidates = <MediaItem>[
      ...favorites,
      if (lastMovie != null) lastMovie,
      if (lastSeries != null) lastSeries,
    ];
    setState(() => _storedSuggestions = candidates);
  }

  List<MediaItem> _suggestionsFor(
    String query,
    List<MediaItem> movies,
    List<MediaItem> series,
  ) {
    final normalizedQuery = _normalizeTitle(query);
    if (normalizedQuery.isEmpty) return [];

    final allItems = <MediaItem>[...movies, ...series, ..._storedSuggestions];
    final seen = <String>{};
    final matches = <MediaItem>[];

    for (final item in allItems) {
      final key = '${item.type}:${item.id}';
      if (item.title.trim().isEmpty || !seen.add(key)) continue;
      if (_normalizeTitle(item.title).startsWith(normalizedQuery)) {
        matches.add(item);
      }
    }

    matches.sort((a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));
    return matches.take(7).toList();
  }

  void _openSuggestion(
    BuildContext context,
    MediaItem item,
    SearchProvider searchProvider,
  ) {
    searchProvider.clearSearch();
    _searchController.clear();
    setState(() => _showSuggestions = false);

    // Suggestions may come from different catalogue/cache sources. Accept
    // common API spellings for series, and navigate before any disk I/O.
    final mediaType = item.type.trim().toLowerCase();
    final isMovie = mediaType == 'movie' || mediaType == 'film';
    final isSeries = mediaType == 'serie' ||
        mediaType == 'series' ||
        mediaType == 'tv' ||
        mediaType == 'show';

    if (isMovie) {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => SingleMovieScreen(movie: item)),
      );
    } else if (isSeries) {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => SingleSeriesScreen(series: item)),
      );
    }
    // Each detail screen persists the selected item itself. This keeps
    // navigation immediate and prevents storage latency from blocking taps.
  }

  String _friendlySearchError(String error) {
    if (error.contains('500')) {
      return 'سرور جست‌وجو در حال حاضر خطای داخلی می‌دهد (HTTP 500). این خطا از سمت سرویس داده‌هاست، نه لزوماً اتصال اینترنت شما.';
    }
    if (error.contains('404')) {
      return 'نشانی سرویس جست‌وجو در سرور پیدا نشد (HTTP 404).';
    }
    return 'دریافت نتایج جست‌وجو ناموفق بود. لطفاً کمی بعد دوباره تلاش کنید.';
  }

  @override
  void dispose() {
    _searchController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final content = Padding(
        padding: EdgeInsets.all(widget.embedded ? 0 : 20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!widget.embedded) ...[
              Text('جست‌وجو', style: TextStyle(fontFamily: 'Vazirmatn', fontSize: 28, fontWeight: FontWeight.bold)),
              const SizedBox(height: 24),
            ],
            Consumer3<SearchProvider, MovieProvider, SeriesProvider>(
              builder: (context, searchProvider, movieProvider, seriesProvider, child) {
                return TextField(
                  controller: _searchController,
                  focusNode: _focusNode,
                  textDirection: _searchTextDirection,
                  onChanged: (value) {
                    setState(() {
                      _searchTextDirection = _directionFor(value);
                      _showSuggestions = value.trim().isNotEmpty;
                    });
                    searchProvider.updateSearchQuery(value);
                  },
                  onSubmitted: (value) {
                    setState(() => _showSuggestions = false);
                    if (value.trim().isNotEmpty) {
                      searchProvider.triggerSearch(
                        localItems: [
                          ...movieProvider.movies,
                          ...seriesProvider.series,
                          ..._storedSuggestions,
                        ],
                      );
                    }
                  },
                  decoration: InputDecoration(
                    hintText: 'جست‌وجوی فیلم و سریال…',
                    hintStyle: TextStyle(fontFamily: 'Vazirmatn', color: Theme.of(context).textTheme.bodyMedium?.color),
                    prefixIcon: IconButton(
                      icon: Icon(Icons.search, color: Theme.of(context).iconTheme.color),
                      onPressed: () {
                        setState(() => _showSuggestions = false);
                        if (_searchController.text.trim().isNotEmpty) {
                          searchProvider.triggerSearch(
                            localItems: [
                              ...movieProvider.movies,
                              ...seriesProvider.series,
                              ..._storedSuggestions,
                            ],
                          );
                        }
                      },
                    ),
                    suffixIcon: searchProvider.searchQuery.isNotEmpty
                        ? IconButton(
                            icon: Icon(Icons.clear, color: Theme.of(context).iconTheme.color),
                            onPressed: () {
                              _searchController.clear();
                              setState(() {
                                _searchTextDirection = TextDirection.rtl;
                                _showSuggestions = false;
                              });
                              searchProvider.clearSearch();
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: Theme.of(context).colorScheme.surfaceVariant,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  ),
                );
              },
            ),
            Consumer3<SearchProvider, MovieProvider, SeriesProvider>(
              builder: (context, searchProvider, movieProvider, seriesProvider, child) {
                if (!_showSuggestions || searchProvider.searchQuery.trim().isEmpty) return const SizedBox.shrink();

                final suggestions = _suggestionsFor(searchProvider.searchQuery, movieProvider.movies, seriesProvider.series);
                if (suggestions.isEmpty) return const SizedBox.shrink();

                return Container(
                  margin: const EdgeInsets.only(top: 8),
                  constraints: const BoxConstraints(maxHeight: 280),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 14, offset: const Offset(0, 5))],
                  ),
                  child: ListView.separated(
                    shrinkWrap: true,
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    itemCount: suggestions.length,
                    separatorBuilder: (_, __) => Divider(height: 1, indent: 64, endIndent: 12, color: Theme.of(context).colorScheme.outlineVariant),
                    itemBuilder: (context, index) {
                      final item = suggestions[index];
                      final isMovie = item.type == 'movie';
                      return ListTile(
                        dense: true,
                        leading: ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: item.image.isNotEmpty
                              ? Image.network(item.image, width: 40, height: 54, fit: BoxFit.cover, errorBuilder: (_, __, ___) => _suggestionIcon(context, isMovie))
                              : _suggestionIcon(context, isMovie),
                        ),
                        title: Text(item.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontFamily: 'Vazirmatn')),
                        subtitle: Text(
                          (isMovie ? 'فیلم' : 'سریال') + (item.year > 0 ? ' • ' + PersianText.digits(item.year) : ''),
                          style: TextStyle(fontFamily: 'Vazirmatn', color: Theme.of(context).colorScheme.onSurfaceVariant),
                        ),
                        trailing: const Icon(Icons.north_west, size: 18),
                        onTap: () => _openSuggestion(context, item, searchProvider),
                      );
                    },
                  ),
                );
              },
            ),
            const SizedBox(height: 24),
            if (!widget.embedded)
              Expanded(child: Consumer<SearchProvider>(
                builder: (context, searchProvider, child) {
                  if (searchProvider.isLoading) return const Center(child: CircularProgressIndicator());

                  if (searchProvider.localSearchResults.isNotEmpty) {
                    return _buildLocalSearchResultsGrid(
                      searchProvider.localSearchResults,
                      searchProvider,
                    );
                  }

                  if (searchProvider.errorMessage != null) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.cloud_off_outlined, size: 42, color: Theme.of(context).colorScheme.error),
                          const SizedBox(height: 14),
                          Text(_friendlySearchError(searchProvider.errorMessage!), textAlign: TextAlign.center, style: TextStyle(fontFamily: 'Vazirmatn', fontSize: 16, color: Theme.of(context).colorScheme.error)),
                          const SizedBox(height: 16),
                          ElevatedButton(onPressed: searchProvider.triggerSearch, child: Text('تلاش دوباره', style: TextStyle(fontFamily: 'Vazirmatn'))),
                        ],
                      ),
                    );
                  }

                  if (searchProvider.searchResults.isNotEmpty) return _buildSearchResultsGrid(searchProvider.searchResults);
                  if (searchProvider.hasSearched && searchProvider.searchQuery.isNotEmpty && !searchProvider.isLoading) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.search_off, size: 48, color: Theme.of(context).colorScheme.onSurfaceVariant),
                          const SizedBox(height: 16),
                          Text('نتیجه‌ای یافت نشد', style: TextStyle(fontFamily: 'Vazirmatn', fontSize: 18, color: Theme.of(context).colorScheme.onSurface)),
                          const SizedBox(height: 8),
                          Text('عبارت جست‌وجو را تغییر دهید', style: TextStyle(fontFamily: 'Vazirmatn', fontSize: 14, color: Theme.of(context).colorScheme.onSurfaceVariant)),
                        ],
                      ),
                    );
                  }

                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.search, size: 48, color: Theme.of(context).colorScheme.onSurfaceVariant),
                        const SizedBox(height: 16),
                        Text('جست‌وجوی فیلم و سریال', style: TextStyle(fontFamily: 'Vazirmatn', fontSize: 20, color: Theme.of(context).colorScheme.onSurface)),
                        const SizedBox(height: 8),
                        Text('برای شروع یک کلمهٔ کلیدی وارد کنید', style: TextStyle(fontFamily: 'Vazirmatn', fontSize: 14, color: Theme.of(context).colorScheme.onSurfaceVariant)),
                      ],
                    ),
                  );
                },
              ),
            ))
            else
              Consumer<SearchProvider>(
                builder: (context, provider, child) {
                  final showResults = provider.isLoading ||
                      provider.hasSearched ||
                      provider.errorMessage != null ||
                      provider.searchResults.isNotEmpty ||
                      provider.localSearchResults.isNotEmpty;
                  if (!showResults) return const SizedBox.shrink();
                  return SizedBox(height: 360, child: Consumer<SearchProvider>(
                builder: (context, searchProvider, child) {
                  if (searchProvider.isLoading) return const Center(child: CircularProgressIndicator());

                  if (searchProvider.localSearchResults.isNotEmpty) {
                    return _buildLocalSearchResultsGrid(
                      searchProvider.localSearchResults,
                      searchProvider,
                    );
                  }

                  if (searchProvider.errorMessage != null) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.cloud_off_outlined, size: 42, color: Theme.of(context).colorScheme.error),
                          const SizedBox(height: 14),
                          Text(_friendlySearchError(searchProvider.errorMessage!), textAlign: TextAlign.center, style: TextStyle(fontFamily: 'Vazirmatn', fontSize: 16, color: Theme.of(context).colorScheme.error)),
                          const SizedBox(height: 16),
                          ElevatedButton(onPressed: searchProvider.triggerSearch, child: Text('تلاش دوباره', style: TextStyle(fontFamily: 'Vazirmatn'))),
                        ],
                      ),
                    );
                  }

                  if (searchProvider.searchResults.isNotEmpty) return _buildSearchResultsGrid(searchProvider.searchResults);
                  if (searchProvider.hasSearched && searchProvider.searchQuery.isNotEmpty && !searchProvider.isLoading) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.search_off, size: 48, color: Theme.of(context).colorScheme.onSurfaceVariant),
                          const SizedBox(height: 16),
                          Text('نتیجه‌ای یافت نشد', style: TextStyle(fontFamily: 'Vazirmatn', fontSize: 18, color: Theme.of(context).colorScheme.onSurface)),
                          const SizedBox(height: 8),
                          Text('عبارت جست‌وجو را تغییر دهید', style: TextStyle(fontFamily: 'Vazirmatn', fontSize: 14, color: Theme.of(context).colorScheme.onSurfaceVariant)),
                        ],
                      ),
                    );
                  }

                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.search, size: 48, color: Theme.of(context).colorScheme.onSurfaceVariant),
                        const SizedBox(height: 16),
                        Text('جست‌وجوی فیلم و سریال', style: TextStyle(fontFamily: 'Vazirmatn', fontSize: 20, color: Theme.of(context).colorScheme.onSurface)),
                        const SizedBox(height: 8),
                        Text('برای شروع یک کلمهٔ کلیدی وارد کنید', style: TextStyle(fontFamily: 'Vazirmatn', fontSize: 14, color: Theme.of(context).colorScheme.onSurfaceVariant)),
                      ],
                    ),
                  );
                },
              ),
            ));
                },
              ),,
          ],
        ),
      ),
    );
    return widget.embedded ? content : Scaffold(body: content);
  }

  Widget _buildLocalSearchResultsGrid(
    List<MediaItem> items,
    SearchProvider searchProvider,
  ) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Align(
            alignment: Alignment.centerRight,
            child: Text(
              'نتایج از فهرست بارگذاری‌شده و موارد ذخیره‌شده',
              style: TextStyle(
                fontFamily: 'Vazirmatn',
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                fontSize: 13,
              ),
            ),
          ),
        ),
        Expanded(
          child: GridView.builder(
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
                onTap: () => _openSuggestion(context, item, searchProvider),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _suggestionIcon(BuildContext context, bool isMovie) {
    return Container(
      width: 40,
      height: 54,
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      alignment: Alignment.center,
      child: Icon(isMovie ? Icons.movie_outlined : Icons.tv_outlined, color: Theme.of(context).colorScheme.onSurfaceVariant),
    );
  }

  Widget _buildSearchResultsGrid(List<Poster> posters) {
    return LayoutBuilder(
      builder: (context, _) {
        return GridView.builder(
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(maxCrossAxisExtent: 220, childAspectRatio: 0.68, crossAxisSpacing: 16, mainAxisSpacing: 16),
          itemCount: posters.length,
          itemBuilder: (context, index) {
            final poster = posters[index];
            final mediaItem = poster.toMediaItem();
            return MediaCard(
              mediaItem: mediaItem,
              onTap: () async {
                if (poster.isMovie()) {
                  await StorageUtils.saveMovie(mediaItem);
                  if (context.mounted) Navigator.of(context).push(MaterialPageRoute(builder: (context) => SingleMovieScreen(movie: mediaItem)));
                } else if (poster.isSeries()) {
                  await StorageUtils.saveSeries(mediaItem);
                  if (context.mounted) Navigator.of(context).push(MaterialPageRoute(builder: (context) => SingleSeriesScreen(series: mediaItem)));
                }
              },
            );
          },
        );
      },
    );
  }
}
