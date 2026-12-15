import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/media_item.dart';
import '../platform/vlc_launcher.dart';
import '../repositories/seasons_repository.dart';
import '../utils/persian_text.dart';

void showMediaActions(BuildContext context, MediaItem media) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (_) => MediaActionsSheet(media: media),
  );
}

class MediaActionsSheet extends StatefulWidget {
  final MediaItem media;

  const MediaActionsSheet({super.key, required this.media});

  @override
  State<MediaActionsSheet> createState() => _MediaActionsSheetState();
}

class _MediaActionsSheetState extends State<MediaActionsSheet> {
  List<Season> _seasons = [];
  bool _loading = false;
  String _error = '';
  String? _copiedUrl;

  bool get _isSeries {
    final type = widget.media.type.toLowerCase();
    return type.contains('serie') || type.contains('series');
  }

  @override
  void initState() {
    super.initState();
    if (_isSeries) _loadSeasons();
  }

  Future<void> _loadSeasons() async {
    setState(() {
      _loading = true;
      _error = '';
    });
    try {
      final seasons = await SeasonsRepository().getSeasons(widget.media.id);
      if (!mounted) return;
      setState(() {
        _seasons = seasons;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'دریافت فهرست فصل‌ها ناموفق بود.';
        _loading = false;
      });
    }
  }

  List<Source> _playableSources(List<Source> sources) {
    final trailer = RegExp(
      r'teaser|trailer|تیزر|پیش.?نمایش',
      caseSensitive: false,
    );
    return sources
        .where((source) => !trailer.hasMatch('${source.quality} ${source.type}'))
        .toList();
  }

  Future<void> _play(Source source) async {
    final success = await VLCLauncher.launchInVLC(source.url);
    if (!mounted) return;
    if (!success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('نمی‌توان لینک را در VLC باز کرد')),
      );
    }
  }

  Future<void> _copy(Source source) async {
    await Clipboard.setData(ClipboardData(text: source.url));
    if (!mounted) return;
    setState(() => _copiedUrl = source.url);
    Future<void>.delayed(const Duration(seconds: 2), () {
      if (mounted && _copiedUrl == source.url) {
        setState(() => _copiedUrl = null);
      }
    });
  }

  Widget _sourceRow(Source source) {
    final quality = source.quality.trim().isEmpty
        ? 'کیفیت پیش‌فرض'
        : PersianText.quality(source.quality);
    final format = PersianText.format(source.type);
    final size = PersianText.fileSize(source.size);
    final details = [format, size].where((value) => value.isNotEmpty).join(' · ');

    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsetsDirectional.fromSTEB(12, 6, 10, 8),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(13),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      quality,
                      style: const TextStyle(
                        fontFamily: 'Vazirmatn',
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (details.isNotEmpty)
                      Text(
                        details,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'پخش با VLC',
                onPressed: () => _play(source),
                icon: const Icon(Icons.play_circle_outline_rounded),
                color: Colors.deepOrange,
                visualDensity: VisualDensity.compact,
              ),
              IconButton(
                tooltip: 'کپی لینک دانلود',
                onPressed: () => _copy(source),
                icon: const Icon(Icons.link_rounded),
                color: Colors.blue,
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
          if (_copiedUrl == source.url) ...[
            const SizedBox(height: 4),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFFDDF7EC),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text(
                'لینک دانلود کپی شد',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Vazirmatn',
                  color: Color(0xFF176B4A),
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _episode(Episode episode) {
    final sources = _playableSources(episode.sources);
    return ExpansionTile(
      tilePadding: const EdgeInsetsDirectional.only(start: 16, end: 12),
      childrenPadding: const EdgeInsetsDirectional.fromSTEB(12, 0, 12, 12),
      title: Text(
        PersianText.digits(episode.title),
        style: const TextStyle(fontFamily: 'Vazirmatn'),
      ),
      subtitle: Text(
        sources.isEmpty
            ? 'پیوندی موجود نیست'
            : '${PersianText.digits(sources.length.toString())} کیفیت',
      ),
      children: sources.isEmpty
          ? const []
          : sources.map(_sourceRow).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final mediaTitle = PersianText.digits(widget.media.title);
    final movieSources = _playableSources(widget.media.sources);

    final content = _isSeries
        ? _buildSeriesContent()
        : movieSources.isEmpty
            ? const Padding(
                padding: EdgeInsets.all(20),
                child: Text('پیوند پخش یا دانلودی برای این فیلم موجود نیست.'),
              )
            : ListView(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 18),
                children: movieSources.map(_sourceRow).toList(),
              );

    final sheet = Material(
      color: Theme.of(context).colorScheme.surface,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: _isSeries ? MainAxisSize.max : MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 10, 12, 6),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    _isSeries ? 'انتخاب فصل و قسمت' : 'کیفیت و روش دسترسی',
                    style: const TextStyle(
                      fontFamily: 'Vazirmatn',
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'بستن',
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close_rounded),
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          if (_isSeries)
            Expanded(child: content)
          else
            content,
        ],
      ),
    );

    return _isSeries
        ? FractionallySizedBox(heightFactor: 0.84, child: sheet)
        : sheet;
  }

  Widget _buildSeriesContent() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error.isNotEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_error),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: _loadSeasons,
              icon: const Icon(Icons.refresh),
              label: const Text('تلاش دوباره'),
            ),
          ],
        ),
      );
    }
    if (_seasons.isEmpty) {
      return const Center(child: Text('فصلی برای این سریال پیدا نشد.'));
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 24),
      children: _seasons.map((season) {
        final episodeCount = season.episodes.length;
        return Card(
          margin: const EdgeInsets.symmetric(vertical: 5),
          elevation: 0,
          color: Theme.of(context).colorScheme.surfaceContainerLow,
          child: ExpansionTile(
            title: Text(
              PersianText.digits(season.title),
              style: const TextStyle(
                fontFamily: 'Vazirmatn',
                fontWeight: FontWeight.w700,
              ),
            ),
            subtitle: Text('${PersianText.digits(episodeCount.toString())} قسمت'),
            children: season.episodes.map(_episode).toList(),
          ),
        );
      }).toList(),
    );
  }
}
