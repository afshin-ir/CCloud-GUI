import 'package:flutter/material.dart';
import '../models/media_item.dart';
import '../utils/persian_text.dart';

class MediaMetadataGrid extends StatelessWidget {
  final MediaItem item;
  const MediaMetadataGrid({super.key, required this.item});

  String _descriptionValue(List<String> labels) {
    for (final line in item.description.split(RegExp(r'\r?\n'))) {
      final trimmed = line.trim();
      for (final label in labels) {
        final pattern = r'^\s*(?:' + RegExp.escape(label) + r')\s*[:：]\s*(.+)\s*$';
        final match = RegExp(pattern, caseSensitive: false).firstMatch(trimmed);
        if (match != null) return match.group(1)!.trim();
      }
    }
    return '';
  }

  String _joinUnique(Iterable<String> values) {
    final unique = <String>[];
    for (final value in values) {
      final clean = value.trim();
      if (clean.isNotEmpty && !unique.contains(clean)) unique.add(clean);
    }
    return unique.join(' و ');
  }

  String _sizeInMegabytes(String raw) {
    final value = raw.trim();
    if (value.isEmpty) return '';
    final normalized = value.replaceAll(',', '.');
    final unitMatch = RegExp(
      r'(kb|kib|mb|mib|gb|gib|bytes?|بایت|کیلوبایت|مگابایت|گیگابایت)',
      caseSensitive: false,
    ).firstMatch(normalized);
    final numberMatch = RegExp(r'\d+(?:\.\d+)?').firstMatch(normalized);
    if (numberMatch == null) return value;
    final amount = double.tryParse(numberMatch.group(0)!);
    if (amount == null) return value;
    final unit = unitMatch?.group(0).toLowerCase() ?? 'bytes';
    final mb = (unit == 'gb' || unit == 'gib' || unit == 'گیگابایت')
        ? amount * 1024
        : (unit == 'kb' || unit == 'kib' || unit == 'کیلوبایت')
            ? amount / 1024
            : (unit == 'mb' || unit == 'mib' || unit == 'مگابایت')
                ? amount
                : amount / (1024 * 1024);
    final shown = mb >= 10 ? mb.round().toString() : mb.toStringAsFixed(1);
    return '\${PersianText.digits(shown)} مگابایت';
  }

  @override
  Widget build(BuildContext context) {
    final sourceFormats = _joinUnique(item.sources.map((s) => PersianText.format(s.type)));
    final sourceQualities = _joinUnique(item.sources.map((s) => PersianText.quality(s.quality)));
    final sourceSizes = _joinUnique(item.sources.map((s) => _sizeInMegabytes(s.size)));
    final originalName = _descriptionValue(['نام اصلی', 'Original Name']);
    final persianName = _descriptionValue(['نام فارسی', 'نام پارسی']);
    final releaseDate = _descriptionValue(['تاریخ انتشار', 'تاریخ عرضه', 'Release Date']);
    final descriptionSize = _descriptionValue(['حجم', 'اندازه فایل', 'حجم فایل', 'Size']);
    final metadata = <MapEntry<String, String>>[
      MapEntry('نام اصلی', originalName),
      MapEntry('نام فارسی', persianName.isNotEmpty ? persianName : item.title),
      MapEntry('ژانر', item.genres.map((g) => g.title).where((v) => v.trim().isNotEmpty).join('، ')),
      MapEntry('محصول', item.countries.map((c) => c.title).where((v) => v.trim().isNotEmpty).join('، ')),
      MapEntry('تاریخ انتشار', releaseDate.isNotEmpty ? releaseDate : (item.year > 0 ? item.year.toString() : '')),
      MapEntry('زبان', _descriptionValue(['زبان', 'زبان اصلی', 'Language'])),
      MapEntry('فرمت', sourceFormats.isNotEmpty ? sourceFormats : _descriptionValue(['فرمت', 'Format'])),
      MapEntry('کیفیت', sourceQualities.isNotEmpty ? sourceQualities : _descriptionValue(['کیفیت', 'Quality'])),
      MapEntry('حجم', sourceSizes.isNotEmpty ? sourceSizes : _sizeInMegabytes(descriptionSize)),
    ];

    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final entry in metadata)
          if (entry.value.trim().isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 92,
                    child: Text(
                      '\${entry.key}:',
                      style: TextStyle(
                        fontFamily: 'Vazirmatn',
                        fontSize: 11,
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      entry.key == 'کیفیت' ? entry.value : PersianText.digits(entry.value),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: 'Vazirmatn',
                        fontSize: 12,
                        color: theme.textTheme.bodyLarge?.color,
                      ),
                    ),
                  ),
                ],
              ),
            ),
      ],
    );
  }
}
