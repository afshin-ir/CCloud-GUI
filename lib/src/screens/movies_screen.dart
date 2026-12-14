import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../widgets/media_card.dart';
import '../screens/single_movie_screen.dart';
import '../providers/movie_provider.dart';
import '../providers/genre_provider.dart';
import '../models/media_item.dart';
import '../utils/storage_utils.dart';

class MoviesScreen extends StatefulWidget {
  const MoviesScreen({super.key});

  @override
  State<MoviesScreen> createState() => _MoviesScreenState();
}

class _MoviesScreenState extends State<MoviesScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final genreProvider = Provider.of<GenreProvider>(context, listen: false);
      if (genreProvider.genres.isEmpty && !genreProvider.isLoading) {
        genreProvider.loadGenres();
      }
      final movieProvider = Provider.of<MovieProvider>(context, listen: false);
      if (movieProvider.movies.isEmpty) {
        movieProvider.loadMovies();
      }
    });

    _scrollController.addListener(_scrollListener);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_scrollListener);
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollListener() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      final movieProvider = Provider.of<MovieProvider>(context, listen: false);
      if (!movieProvider.isLoading && movieProvider.hasMore) {
        movieProvider.loadMovies();
      }
    }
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
              'فیلم‌ها',
              style: GoogleFonts.vazirmatn(
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 24),
            // Filter and sort options
            Wrap(
              spacing: 12,
              runSpacing: 10,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                // Genre dropdown
                Consumer<GenreProvider>(
                  builder: (context, genreProvider, child) {
                    return SizedBox(
                      width: 220,
                      child: DropdownButtonFormField<int>(
                        value: genreProvider.selectedGenreId,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'ژانر',
                          prefixIcon: Icon(Icons.movie_filter_outlined),
                          contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        ),
                        borderRadius: BorderRadius.circular(14),
                        items: [
                          const DropdownMenuItem<int>(
                            value: 0,
                            child: Text('همهٔ ژانرها'),
                          ),
                          ...genreProvider.genres.map(
                            (genre) => DropdownMenuItem<int>(
                              value: genre.id,
                              child: Text(genre.title, overflow: TextOverflow.ellipsis),
                            ),
                          ),
                        ],
                        onChanged: (id) {
                          if (id == null) return;
                          genreProvider.selectGenre(id);
                          context.read<MovieProvider>().selectGenre(id);
                        },
                      ),
                    );
                  },
                ),
                const SizedBox(width: 20),
                // Sort filter dropdown
                Consumer<MovieProvider>(
                  builder: (context, movieProvider, child) {
                    return DropdownButton<FilterType>(
                      value: movieProvider.selectedFilter,
                      items: const [
                        DropdownMenuItem(
                          value: FilterType.defaultFilter,
                          child: Text('پیش‌فرض'),
                        ),
                        DropdownMenuItem(
                          value: FilterType.byYear,
                          child: Text('بر اساس سال'),
                        ),
                        DropdownMenuItem(
                          value: FilterType.byImdb,
                          child: Text('بر پایهٔ امتیاز IMDb'),
                        ),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          movieProvider.selectFilter(value);
                        }
                      },
                    );
                  },
                ),
                const SizedBox(width: 20),
                // Refresh button
                IconButton(
                  icon: const Icon(Icons.refresh),
                  onPressed: () {
                    final movieProvider = Provider.of<MovieProvider>(
                      context,
                      listen: false,
                    );
                    movieProvider.refreshMovies();
                  },
                ),
              ],
            ),
            const SizedBox(height: 20),
            // Movie grid
            Expanded(
              child: Consumer<MovieProvider>(
                builder: (context, movieProvider, child) {
                  if (movieProvider.isLoading && movieProvider.movies.isEmpty) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (movieProvider.errorMessage.isNotEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text('دریافت فهرست فیلم‌ها ناموفق بود. اتصال اینترنت را بررسی کنید.'),
                          const SizedBox(height: 20),
                          ElevatedButton(
                            onPressed: movieProvider.refreshMovies,
                            child: const Text('تلاش مجدد'),
                          ),
                        ],
                      ),
                    );
                  }

                  if (movieProvider.movies.isEmpty) {
                    return const Center(child: Text('فیلمی یافت نشد'));
                  }

                  return LayoutBuilder(
      builder: (context, _) {
        return GridView.builder(
                        controller: _scrollController,
                        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 220,
          childAspectRatio: 0.68,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
        ),
                        itemCount:
                            movieProvider.movies.length +
                            (movieProvider.hasMore ? 1 : 0),
                        itemBuilder: (context, index) {
                          if (index == movieProvider.movies.length) {
                            // Loading indicator for pagination
                            return const Center(
                              child: Padding(
                                padding: EdgeInsets.all(8.0),
                                child: CircularProgressIndicator(),
                              ),
                            );
                          }

                          final movie = movieProvider.movies[index];
                          return MediaCard(
                            mediaItem: MediaItem(
                              id: movie.id,
                              type: movie.type,
                              title: movie.title,
                              description: movie.description,
                              year: movie.year,
                              imdb: movie.imdb,
                              rating: movie.rating,
                              duration: movie.duration,
                              image: movie.image,
                              cover: movie.cover,
                              genres: movie.genres
                                  .map((g) => Genre(id: g.id, title: g.title))
                                  .toList(),
                              sources: movie.sources
                                  .map(
                                    (s) => Source(
                                      id: s.id,
                                      quality: s.quality,
                                      type: s.type,
                                      url: s.url,
                                    ),
                                  )
                                  .toList(),
                              countries: movie.countries
                                  .map(
                                    (c) => Country(
                                      id: c.id,
                                      title: c.title,
                                      image: c.image,
                                    ),
                                  )
                                  .toList(),
                            ),
                            onTap: () async {
                              // Save movie to storage and navigate to single movie screen
                              await StorageUtils.saveMovie(movie);
                              if (context.mounted) {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        SingleMovieScreen(movie: movie),
                                  ),
                                );
                              }
                            },
                          );
                        },
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
