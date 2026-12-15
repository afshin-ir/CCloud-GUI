import 'package:flutter/material.dart';
import '../models/media_item.dart';
import '../utils/storage_utils.dart';
import '../utils/persian_text.dart';

class MediaCard extends StatefulWidget {
  final MediaItem mediaItem;
  final VoidCallback onTap;
  final bool showFavoriteButton;
  final bool isNew;

  const MediaCard({
    super.key,
    required this.mediaItem,
    required this.onTap,
    this.showFavoriteButton = true,
    this.isNew = false,
  });

  @override
  State<MediaCard> createState() => _MediaCardState();
}

class _MediaCardState extends State<MediaCard> {
  bool _isFavorite = false;

  @override
  void initState() {
    super.initState();
    _checkFavoriteStatus();
  }

  @override
  void didUpdateWidget(covariant MediaCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.mediaItem.id != widget.mediaItem.id ||
        oldWidget.mediaItem.type != widget.mediaItem.type) {
      _checkFavoriteStatus();
    }
  }

  Future<void> _checkFavoriteStatus() async {
    final isFavorite = await StorageUtils.isFavorite(
      widget.mediaItem.id,
      widget.mediaItem.type,
    );
    if (!mounted) return;
    setState(() => _isFavorite = isFavorite);
  }

  Future<void> _toggleFavorite() async {
    final nextValue = !_isFavorite;
    if (nextValue) {
      await StorageUtils.addToFavorites(widget.mediaItem);
    } else {
      await StorageUtils.removeFromFavorites(
        widget.mediaItem.id,
        widget.mediaItem.type,
      );
    }
    if (!mounted) return;
    setState(() => _isFavorite = nextValue);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            nextValue
                ? 'به علاقه‌مندی‌ها اضافه شد'
                : 'از علاقه‌مندی‌ها حذف شد',
          ),
          duration: const Duration(seconds: 1),
        ),
      );
  }

  Widget _placeholder(BuildContext context, bool isDark) {
    final theme = Theme.of(context);
    return Container(
      color: isDark ? const Color(0xFF202A3A) : const Color(0xFFE7EAF1),
      alignment: Alignment.center,
      child: Icon(
        Icons.movie_outlined,
        size: 44,
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );
  }

  Widget _posterImage(BuildContext context, bool isDark) {
    final primaryUrl = widget.mediaItem.image.trim();
    final fallbackUrl = widget.mediaItem.cover.trim();

    Widget networkImage(String url, {required bool allowFallback}) {
      return Image.network(
        url,
        fit: BoxFit.cover,
        // Poster cards are about 220 logical pixels wide; decode near 2x
        // display size to reduce memory use on large image collections.
        cacheWidth: 440,
        cacheHeight: 646,
        filterQuality: FilterQuality.low,
        gaplessPlayback: true,
        errorBuilder: (context, error, stackTrace) {
          if (allowFallback &&
              fallbackUrl.isNotEmpty &&
              fallbackUrl != url) {
            return networkImage(fallbackUrl, allowFallback: false);
          }
          return _placeholder(context, isDark);
        },
      );
    }

    if (primaryUrl.isNotEmpty) {
      return networkImage(primaryUrl, allowFallback: true);
    }
    if (fallbackUrl.isNotEmpty) {
      return networkImage(fallbackUrl, allowFallback: false);
    }
    return _placeholder(context, isDark);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final duration = PersianText.duration(widget.mediaItem.duration);

    return Material(
      color: theme.colorScheme.surface,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: widget.onTap,
        child: Stack(
          fit: StackFit.expand,
          children: [
            _posterImage(context, isDark),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: const [0, 0.42, 1],
                  colors: [
                    Colors.black.withOpacity(0.25),
                    Colors.transparent,
                    Colors.black.withOpacity(0.92),
                  ],
                ),
              ),
            ),
            Positioned(
              top: 10,
              right: 10,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.58),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 5,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.star_rounded,
                        color: Color(0xFFFFC857),
                        size: 15,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        PersianText.digits(
                          widget.mediaItem.imdb.toStringAsFixed(1),
                        ),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (widget.isNew)
              Positioned(
                top: 52,
                left: 10,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary,
                    borderRadius: BorderRadius.circular(7),
                  ),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                    child: Text(
                      'جدید',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ),
            if (widget.showFavoriteButton)
              Positioned(
                top: 6,
                left: 6,
                child: IconButton(
                  tooltip: _isFavorite
                      ? 'حذف از علاقه‌مندی‌ها'
                      : 'افزودن به علاقه‌مندی‌ها',
                  onPressed: _toggleFavorite,
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.black.withOpacity(0.52),
                    foregroundColor: _isFavorite
                        ? const Color(0xFFFF6B81)
                        : Colors.white,
                    minimumSize: const Size(38, 38),
                    padding: const EdgeInsets.all(8),
                  ),
                  icon: Icon(
                    _isFavorite ? Icons.favorite : Icons.favorite_border,
                    size: 19,
                  ),
                ),
              ),
            Positioned(
              right: 12,
              left: 12,
              bottom: 13,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    PersianText.digits(widget.mediaItem.title),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      height: 1.45,
                      fontWeight: FontWeight.w800,
                      shadows: [
                        Shadow(
                          color: Colors.black54,
                          blurRadius: 8,
                          offset: Offset(0, 1),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 7),
                  Row(
                    children: [
                      Text(
                        PersianText.digits(widget.mediaItem.year),
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.86),
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (duration.isNotEmpty) ...[
                        const SizedBox(width: 8),
                        Container(
                          width: 3,
                          height: 3,
                          decoration: const BoxDecoration(
                            color: Colors.white70,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            duration,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.86),
                              fontSize: 11,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}