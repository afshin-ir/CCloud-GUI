import 'package:flutter/material.dart';
import '../models/media_item.dart';
import '../utils/storage_utils.dart';
import '../utils/persian_text.dart';

class MediaCard extends StatefulWidget {
  final MediaItem mediaItem;
  final VoidCallback onTap;
  final bool showFavoriteButton;

  const MediaCard({
    super.key,
    required this.mediaItem,
    required this.onTap,
    this.showFavoriteButton = true,
  });

  @override
  State<MediaCard> createState() => _MediaCardState();
}

class _MediaCardState extends State<MediaCard> {
  bool _isHovered = false;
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
    setState(() {
      _isFavorite = isFavorite;
    });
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedScale(
        scale: _isHovered ? 1.025 : 1,
        duration: const Duration(milliseconds: 160),
        curve: Curves.easeOut,
        child: Material(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(16),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: widget.onTap,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.network(
                  widget.mediaItem.image,
                  fit: BoxFit.cover,
                  filterQuality: FilterQuality.medium,
                  loadingBuilder: (context, child, progress) {
                    if (progress == null) return child;
                    return Container(
                      color: isDark
                          ? const Color(0xFF202A3A)
                          : const Color(0xFFE7EAF1),
                      alignment: Alignment.center,
                      child: const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    );
                  },
                  errorBuilder: (context, error, stackTrace) => Container(
                    color: isDark
                        ? const Color(0xFF202A3A)
                        : const Color(0xFFE7EAF1),
                    alignment: Alignment.center,
                    child: Icon(
                      Icons.movie_outlined,
                      size: 44,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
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
                          const Icon(Icons.star_rounded,
                              color: Color(0xFFFFC857), size: 15),
                          const SizedBox(width: 4),
                          Text(
                            PersianText.digits(widget.mediaItem.imdb.toStringAsFixed(1)),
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
                          if (widget.mediaItem.duration != null &&
                              PersianText.digits(widget.mediaItem.duration!).isNotEmpty) ...[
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
                                widget.mediaItem.duration!,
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
                Positioned.fill(
                  child: IgnorePointer(
                    child: AnimatedOpacity(
                      opacity: _isHovered ? 1 : 0,
                      duration: const Duration(milliseconds: 160),
                      child: Container(
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: theme.colorScheme.primary.withOpacity(0.8),
                            width: 2,
                          ),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Center(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primary,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.25),
                                  blurRadius: 14,
                                ),
                              ],
                            ),
                            child: const Padding(
                              padding: EdgeInsets.all(12),
                              child: Icon(
                                Icons.play_arrow_rounded,
                                color: Colors.white,
                                size: 28,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
