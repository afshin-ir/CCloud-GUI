import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter/services.dart';
import '../models/media_item.dart';
import '../utils/storage_utils.dart';
import '../utils/persian_text.dart';
import '../platform/vlc_launcher.dart';
import '../services/english_wikipedia_plot_service.dart';

class SingleMovieScreen extends StatefulWidget {
  final MediaItem movie;

  const SingleMovieScreen({super.key, required this.movie});

  @override
  State<SingleMovieScreen> createState() => _SingleMovieScreenState();
}

class _SingleMovieScreenState extends State<SingleMovieScreen> {
  late MediaItem _movie;
  bool _isFavorite = false;
  int _selectedSourceIndex = -1;
  late Future<Map<String, String>?> _plotFuture;

  @override
  void initState() {
    super.initState();
    _movie = widget.movie;
    _plotFuture = EnglishWikipediaPlotService.getPersianPlot(title: _movie.title, year: _movie.year);
    _saveMovieToStorage();
    _checkFavoriteStatus();
  }

  Future<void> _checkFavoriteStatus() async {
    final isFav = await StorageUtils.isFavorite(_movie.id, _movie.type);
    if (!mounted) return;
    setState(() {
      _isFavorite = isFav;
    });
  }

  Future<void> _saveMovieToStorage() async {
    await StorageUtils.saveMovie(_movie);
  }

  Future<void> _toggleFavorite() async {
    if (_isFavorite) {
      await StorageUtils.removeFromFavorites(_movie.id, _movie.type);
    } else {
      await StorageUtils.addToFavorites(_movie);
    }
    if (!mounted) return;
    setState(() {
      _isFavorite = !_isFavorite;
    });

    // Show snackbar
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isFavorite
                ? 'به علاقه‌مندی‌ها اضافه شد'
                : 'از علاقه‌مندی‌ها حذف شد',
          ),
          duration: const Duration(seconds: 1),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // Movie header with parallax effect
          SliverAppBar(
            expandedHeight: 320,
            pinned: true,
            stretch: true,
            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
            leading: IconButton(
              icon: Icon(
                Icons.arrow_back,
                color: Theme.of(context).iconTheme.color,
              ),
              onPressed: () => Navigator.of(context).pop(),
            ),
            actions: [
              IconButton(
                icon: Icon(
                  _isFavorite ? Icons.favorite : Icons.favorite_border,
                  color: _isFavorite
                      ? Theme.of(context).colorScheme.primary
                      : Theme.of(context).iconTheme.color,
                ),
                onPressed: _toggleFavorite,
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  // A clean header: show the original poster without a backdrop.
                  // No decorative backdrop: keep the header focused on the poster.
                  // Movie poster and details overlay
                  Positioned(
                    bottom: 8,
                    left: 20,
                    right: 20,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        // Movie poster with enhanced styling
                        Hero(
                          tag: 'movie_poster_${_movie.id}',
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: isDarkMode
                                      ? Colors.black.withOpacity(0.5)
                                      : Colors.black.withOpacity(0.3),
                                  blurRadius: 20,
                                  offset: const Offset(0, 10),
                                ),
                              ],
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(16),
                              child: Image.network(
                                _movie.image,
                                width: 160,
                                height: 235,
                                fit: BoxFit.contain,
                                filterQuality: FilterQuality.high,
                                errorBuilder: (context, error, stackTrace) => Container(
                                  width: 150,
                                  height: 220,
                                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                                  alignment: Alignment.center,
                                  child: const Icon(Icons.movie_outlined, size: 40),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 20),
                        Expanded(
                          child: Text(
                            PersianText.digits(_movie.title),
                            style: TextStyle(fontFamily: 'Vazirmatn', fontSize: 24, fontWeight: FontWeight.bold, color: Theme.of(context).textTheme.titleLarge?.color),
                          ),
                        )
                        ,
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          SliverToBoxAdapter(child: _buildPlotSection()),

          // Content below the header
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Playback qualities only
                  // Sources/Quality options with enhanced styling
                  if (_movie.sources.any((source) => !RegExp(r'teaser|trailer|تیزر|پیش.?نمایش', caseSensitive: false).hasMatch('${source.quality} ${source.type}'))) ...[
                    Text(
                      'کیفیت‌های موجود',
                      style: TextStyle(fontFamily: 'Vazirmatn',
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Column(
                      children: _movie.sources.where((source) => !RegExp(r'teaser|trailer|تیزر|پیش.?نمایش', caseSensitive: false).hasMatch('${source.quality} ${source.type}')).toList().asMap().entries.map((entry) {
                        final index = entry.key;
                        final source = entry.value;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Container(
                            decoration: BoxDecoration(
                              color: isDarkMode
                                  ? Theme.of(context).colorScheme.surfaceVariant
                                  : Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: isDarkMode
                                      ? Colors.black.withOpacity(0.3)
                                      : Colors.grey.withOpacity(0.2),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: ListTile(
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 6,
                              ),
                              title: Text(
                                PersianText.quality(source.quality),
                                style: TextStyle(fontFamily: 'Vazirmatn',
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                  color: Theme.of(context).textTheme.bodyLarge?.color,
                                ),
                              ),
                              subtitle: PersianText.fileSize(source.size).isEmpty
                                  ? null
                                  : Text(
                                      PersianText.fileSize(source.size),
                                      style: TextStyle(
                                        fontFamily: 'Vazirmatn',
                                        fontSize: 13,
                                        color: Theme.of(context).textTheme.bodySmall?.color,
                                      ),
                                    ),
                              
                              trailing: Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Theme.of(context).colorScheme.primary,
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: const Icon(
                                  Icons.play_arrow,
                                  color: Colors.white,
                                ),
                              ),
                              onTap: () {
                                setState(() {
                                  _selectedSourceIndex = index;
                                });
                                _showSourceOptionsDialog(source);
                              },
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],

                  const SizedBox(height: 8),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlotSection() {
    return FutureBuilder<Map<String, String>?>(
      future: _plotFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 18),
            child: Center(child: SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2))),
          );
        }
        final result = snapshot.data;
        final plot = result?['text'];
        if (result == null || plot == null || plot.trim().isEmpty) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
          child: Directionality(
            textDirection: TextDirection.rtl,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  plot,
                  textAlign: TextAlign.justify,
                  style: TextStyle(fontFamily: 'Vazirmatn', fontSize: 15, height: 1.9, color: Theme.of(context).textTheme.bodyLarge?.color),
                ),
                const SizedBox(height: 8),
                InkWell(
                  onTap: () async {
                    final url = Uri.tryParse(result['sourceUrl'] ?? '');
                    if (url != null) await launchUrl(url, mode: LaunchMode.externalApplication);
                  },
                  child: Text(
                    'منبع: ویکی‌پدیای انگلیسی — ${result['sourceTitle'] ?? ''}',
                    style: TextStyle(fontFamily: 'Vazirmatn', fontSize: 11, color: Theme.of(context).colorScheme.primary),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showSourceOptionsDialog(Source source) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (context) {
        return SingleChildScrollView(
          child: Container(
            padding: const EdgeInsets.all(25),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Dialog header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'گزینه‌های تماشا',
                      style: TextStyle(fontFamily: 'Vazirmatn',
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Source quality display
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.hd,
                        color: Theme.of(context).colorScheme.primary,
                        size: 32,
                      ),
                      const SizedBox(width: 16),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            PersianText.quality(source.quality),
                            style: TextStyle(fontFamily: 'Vazirmatn',
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            PersianText.format(source.type).isEmpty ? 'فرمت پیشفرض' : PersianText.format(source.type),
                            style: TextStyle(fontFamily: 'Vazirmatn', fontSize: 16,
                              color: Theme.of(context).textTheme.bodyMedium?.color),
                          ),
                          if (PersianText.fileSize(source.size).isNotEmpty)
                            Text(
                              PersianText.fileSize(source.size),
                              style: TextStyle(fontFamily: 'Vazirmatn', fontSize: 13,
                                color: Theme.of(context).textTheme.bodySmall?.color),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 25),

                // Action buttons in Farsi
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () async {
                          Navigator.pop(context);
                          final success = await VLCLauncher.launchInVLC(
                            source.url,
                          );
                          if (!success) {
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'نمی‌توان لینک را در VLC باز کرد',
                                  ),
                                ),
                              );
                            }
                          }
                        },
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: Text(
                          'پخش با VLC',
                          style: TextStyle(fontFamily: 'Vazirmatn',
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 15),

                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          Navigator.pop(context);
                          Clipboard.setData(ClipboardData(text: source.url));
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('لینک کپی شد')),
                            );
                          }
                        },
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: Text(
                          'کپی لینک دانلود',
                          style: TextStyle(fontFamily: 'Vazirmatn',
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 15),

                const SizedBox(height: 10), // Reduced bottom padding
              ],
            ),
          ),
        );
      },
    );
  }
}
