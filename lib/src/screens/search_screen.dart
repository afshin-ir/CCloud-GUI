import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../widgets/media_card.dart';
import '../providers/search_provider.dart';
import '../models/poster.dart';
import '../utils/storage_utils.dart';
import '../screens/single_movie_screen.dart';
import '../screens/single_series_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  TextDirection _searchTextDirection = TextDirection.rtl;

  TextDirection _directionFor(String value) {
    for (final rune in value.runes) {
      final character = String.fromCharCode(rune);
      if (RegExp(r'[A-Za-z]').hasMatch(character)) return TextDirection.ltr;
      if (RegExp(r'[\u0600-\u06FF]').hasMatch(character)) return TextDirection.rtl;
    }
    return TextDirection.rtl;
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'جست‌وجو',
              style: TextStyle(fontFamily: 'Vazirmatn',
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 24),
            // Search bar
            Consumer<SearchProvider>(
              builder: (context, searchProvider, child) {
                return TextField(
                  controller: _searchController,
                  focusNode: _focusNode,
                  textDirection: _searchTextDirection,
                  onChanged: (value) {
                    final direction = _directionFor(value);
                    if (direction != _searchTextDirection) {
                      setState(() => _searchTextDirection = direction);
                    }
                    searchProvider.updateSearchQuery(value);
                  },
                  onSubmitted: (value) {
                    if (value.isNotEmpty) {
                      searchProvider.triggerSearch();
                    }
                  },
                  decoration: InputDecoration(
                    hintText: 'جست‌وجوی فیلم و سریال…',
                    hintStyle: TextStyle(fontFamily: 'Vazirmatn',
                      color: Theme.of(context).textTheme.bodyMedium?.color,
                    ),
                    prefixIcon: IconButton(
                      icon: Icon(
                        Icons.search,
                        color: Theme.of(context).iconTheme.color,
                      ),
                      onPressed: () {
                        if (_searchController.text.isNotEmpty) {
                          searchProvider.triggerSearch();
                        }
                      },
                    ),
                    suffixIcon: searchProvider.searchQuery.isNotEmpty
                        ? IconButton(
                            icon: Icon(
                              Icons.clear,
                              color: Theme.of(context).iconTheme.color,
                            ),
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _searchTextDirection = TextDirection.rtl);
                              searchProvider.clearSearch();
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: Theme.of(context).colorScheme.surfaceVariant,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 16,
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 24),
            // Search results
            Expanded(
              child: Consumer<SearchProvider>(
                builder: (context, searchProvider, child) {
                  if (searchProvider.isLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (searchProvider.errorMessage != null) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'جست‌وجو انجام نشد. لطفاً اتصال اینترنت را بررسی کنید.',
                            style: TextStyle(fontFamily: 'Vazirmatn',
                              fontSize: 16,
                              color: Theme.of(context).colorScheme.error,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'لطفاً دوباره تلاش کنید',
                            style: TextStyle(fontFamily: 'Vazirmatn',
                              fontSize: 14,
                              color: Theme.of(
                                context,
                              ).textTheme.bodyMedium?.color,
                            ),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: searchProvider.triggerSearch,
                            child: Text(
                              'تلاش مجدد',
                              style: TextStyle(fontFamily: 'Vazirmatn',),
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  if (searchProvider.searchResults.isNotEmpty) {
                    return _buildSearchResultsGrid(
                      searchProvider.searchResults,
                    );
                  }
                  if (searchProvider.hasSearched &&
                      searchProvider.searchQuery.isNotEmpty &&
                      !searchProvider.isLoading) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.search_off,
                            size: 48,
                            color: Theme.of(
                              context,
                            ).colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'نتیجه‌ای یافت نشد',
                            style: TextStyle(fontFamily: 'Vazirmatn',
                              fontSize: 18,
                              color: Theme.of(context).colorScheme.onSurface,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'عبارت جست‌وجو را تغییر دهید',
                            style: TextStyle(fontFamily: 'Vazirmatn',
                              fontSize: 14,
                              color: Theme.of(
                                context,
                              ).colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.search,
                          size: 48,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'جست‌وجوی فیلم و سریال',
                          style: TextStyle(fontFamily: 'Vazirmatn',
                            fontSize: 20,
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'برای شروع یک کلمه کلیدی وارد کنید',
                          style: TextStyle(fontFamily: 'Vazirmatn',
                            fontSize: 14,
                            color: Theme.of(
                              context,
                            ).colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchResultsGrid(List<Poster> posters) {
    return LayoutBuilder(
      builder: (context, _) {
        return GridView.builder(
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 220,
          childAspectRatio: 0.68,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
        ),
                        itemCount: posters.length,
          itemBuilder: (context, index) {
            final poster = posters[index];
            final mediaItem = poster.toMediaItem();
            return MediaCard(
              mediaItem: mediaItem,
              onTap: () async {
                if (poster.isMovie()) {
                  await StorageUtils.saveMovie(mediaItem);
                  if (context.mounted) {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) =>
                            SingleMovieScreen(movie: mediaItem),
                      ),
                    );
                  }
                } else if (poster.isSeries()) {
                  await StorageUtils.saveSeries(mediaItem);
                  if (context.mounted) {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) =>
                            SingleSeriesScreen(series: mediaItem),
                      ),
                    );
                  }
                }
              },
            );
          },
        );
      },
    );
  }
}
