import 'package:flutter/material.dart';
import '../models/media_item.dart';
import '../utils/persian_text.dart';

/// Compact technical and editorial metadata displayed in the detail header.
class MediaMetadataGrid extends StatelessWidget {
  final MediaItem item;

  const MediaMetadataGrid({super.key, required this.item});

  String _descriptionValue(List<String> labels) {
    for (final line in item.description.split(RegExp(r'\r?\n'))) {
      final trimmed = line.trim();
      for (final label in labels) {
        final match = RegExp(
          r'^\s*(?:' + RegExp.escape(label) + r')\s*[:：]\s*(.+)\s*$',
          caseSensitive: false,
        ).firstMatch(trimmed);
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

  @override
  Widget build(BuildContext context) {
    final sourceFormats = _joinUnique(item.sources.map((s) => PersianText.format(s.type)));
    final sourceQualities = _joinUnique(item.sources.map((s) => PersianText.quality(s.quality)));
    final metadata = <MapEntry<String, String>>[
      MapEntry('نام اصلی', _descriptionValue(['نام اصلی', 'Original Name'])),
      MapEntry('امتیاز فیلم', item.imdb > 0 ? PersianText.digits(item.imdb.toStringAsFixed(1)) : '—'),
      MapEntry('نام فارسی', _descriptionValue(['نام فارسی', 'نام پارسی']).isNotEmpty
          ? _descriptionValue(['نام فارسی', 'نام پارسی'])
          : item.title),
      MapEntry('ژانر', item.genres.map((g) => g.title).where((v) => v.trim().isNotEmpty).join('، ')),
      MapEntry('محصول', item.countries.map((c) => c.title).where((v) => v.trim().isNotEmpty).join('، ')),
      MapEntry('تاریخ انتشار', _descriptionValue(['تاریخ انتشار', 'تاریخ عرضه', 'Release Date']).isNotEmpty
          ? _descriptionValue(['تاریخ انتشار', 'تاریخ عرضه', 'Release Date'])
          : (item.year > 0 ? PersianText.digits(item.year) : '')),
      MapEntry('رده سنی', _descriptionValue(['رده سنی', 'رده‌بندی سنی', 'محدودیت سنی', 'Age Rating'])),
      MapEntry('زبان', _descriptionValue(['زبان', 'زبان اصلی', 'Language'])),
      MapEntry('فرمت', sourceFormats.isNotEmpty ? sourceFormats : _descriptionValue(['فرمت', 'Format'])),
      MapEntry('کیفیت', sourceQualities.isNotEmpty ? sourceQualities : _descriptionValue(['کیفیت', 'Quality'])),
      MapEntry('حجم', _descriptionValue(['حجم', 'اندازه فایل', 'حجم فایل', 'Size'])),
    ];

    final theme = Theme.of(context);
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      itemCount: metadata.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisExtent: 58,
        crossAxisSpacing: 8,
        mainAxisSpacing: 6,
      ),
      itemBuilder: (context, index) {
        final entry = metadata[index];
        final rawValue = entry.value.trim();
        final value = rawValue.isEmpty ? '—' : (entry.key == 'کیفیت' ? rawValue : PersianText.digits(rawValue));
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerHighest.withOpacity(0.72),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(entry.key, maxLines: 1, overflow: TextOverflow.ellipsis,
                style: TextStyle(fontFamily: 'Vazirmatn', fontSize: 10,
                  color: theme.colorScheme.primary, fontWeight: FontWeight.w600)),
              const SizedBox(height: 2),
              Text(value, maxLines: 1, overflow: TextOverflow.ellipsis,
                style: TextStyle(fontFamily: 'Vazirmatn', fontSize: 12,
                  color: theme.textTheme.bodyLarge?.color)),
            ],
          ),
        );
      },
    );
  }
}
,
          caseSensitive: false,
        ).firstMatch(trimmed);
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

  @override
  Widget build(BuildContext context) {
    final sourceFormats = _joinUnique(item.sources.map((s) => PersianText.format(s.type)));
    final sourceQualities = _joinUnique(item.sources.map((s) => PersianText.quality(s.quality)));
    final metadata = <MapEntry<String, String>>[
      MapEntry('نام اصلی', _descriptionValue(['نام اصلی', 'Original Name'])),
      MapEntry('امتیاز فیلم', item.imdb > 0 ? PersianText.digits(item.imdb.toStringAsFixed(1)) : '—'),
      MapEntry('نام فارسی', _descriptionValue(['نام فارسی', 'نام پارسی']).isNotEmpty
          ? _descriptionValue(['نام فارسی', 'نام پارسی'])
          : item.title),
      MapEntry('ژانر', item.genres.map((g) => g.title).where((v) => v.trim().isNotEmpty).join('، ')),
      MapEntry('محصول', item.countries.map((c) => c.title).where((v) => v.trim().isNotEmpty).join('، ')),
      MapEntry('تاریخ انتشار', _descriptionValue(['تاریخ انتشار', 'تاریخ عرضه', 'Release Date']).isNotEmpty
          ? _descriptionValue(['تاریخ انتشار', 'تاریخ عرضه', 'Release Date'])
          : (item.year > 0 ? PersianText.digits(item.year) : '')),
      MapEntry('رده سنی', _descriptionValue(['رده سنی', 'رده‌بندی سنی', 'محدودیت سنی', 'Age Rating'])),
      MapEntry('زبان', _descriptionValue(['زبان', 'زبان اصلی', 'Language'])),
      MapEntry('فرمت', sourceFormats.isNotEmpty ? sourceFormats : _descriptionValue(['فرمت', 'Format'])),
      MapEntry('کیفیت', sourceQualities.isNotEmpty ? sourceQualities : _descriptionValue(['کیفیت', 'Quality'])),
      MapEntry('حجم', _descriptionValue(['حجم', 'اندازه فایل', 'حجم فایل', 'Size'])),
    ];

    final theme = Theme.of(context);
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      itemCount: metadata.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisExtent: 58,
        crossAxisSpacing: 8,
        mainAxisSpacing: 6,
      ),
      itemBuilder: (context, index) {
        final entry = metadata[index];
        final rawValue = entry.value.trim();
        final value = rawValue.isEmpty ? '—' : (entry.key == 'کیفیت' ? rawValue : PersianText.digits(rawValue));
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerHighest.withOpacity(0.72),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(entry.key, maxLines: 1, overflow: TextOverflow.ellipsis,
                style: TextStyle(fontFamily: 'Vazirmatn', fontSize: 10,
                  color: theme.colorScheme.primary, fontWeight: FontWeight.w600)),
              const SizedBox(height: 2),
              Text(value, maxLines: 1, overflow: TextOverflow.ellipsis,
                style: TextStyle(fontFamily: 'Vazirmatn', fontSize: 12,
                  color: theme.textTheme.bodyLarge?.color)),
            ],
          ),
        );
      },
    );
  }
}
