/// Helpers for Persian presentation. Keep API values and stored data unchanged.
class PersianText {
  static const _digits = <String>[
    '۰', '۱', '۲', '۳', '۴', '۵', '۶', '۷', '۸', '۹',
  ];

  static String digits(Object? value) {
    return (value?.toString() ?? '').replaceAllMapped(
      RegExp(r'[0-9]'),
      (match) => _digits[int.parse(match.group(0)!)],
    );
  }

  static String _latinDigits(String value) {
    const persian = '۰۱۲۳۴۵۶۷۸۹';
    const latin = '0123456789';
    for (var i = 0; i < persian.length; i++) {
      value = value.replaceAll(persian[i], latin[i]);
    }
    return value;
  }

  /// Localizes Persian metadata while preserving Latin technical values.
  static String description(Object? value) {
    final normalized = digits(value)
        .replaceAll(RegExp(r'[ \t\u00A0]*,'), '،')
        .replaceAll('نام پارسی:', 'نام فارسی:')
        .replaceAll('پارسی', 'فارسی')
        .replaceAll(RegExp(r'\bmkv\b', caseSensitive: false), 'MKV');

    return normalized.split('\n').map((line) {
      final trimmed = line.trimLeft();
      if (trimmed.startsWith('کیفیت:')) {
        final separator = line.indexOf('کیفیت:') + 'کیفیت:'.length;
        return line.substring(0, separator) + ' ' +
            quality(line.substring(separator));
      }
      if (line.contains('زیرنویس چسبیده فارسی')) {
        return line.replaceAll('زیرنویس چسبیده فارسی', 'زیرنویس چسبیده: فارسی');
      }
      if (trimmed.startsWith('حجم:')) {
        return line.replaceAll('+', ' و ');
      }
      return line;
    }).join('\n');
  }

  /// Formats source quality with Latin digits and Persian conjunctions.
  static String quality(Object? value) {
    final raw = _latinDigits((value?.toString() ?? '').trim());
    if (raw.isEmpty) return '';

    // API values may be "720", "720P", or a dotted list such as
    // "480...720...1080". Always display complete quality labels.
    final matches = RegExp(r'\d+\s*[pP]?').allMatches(raw).toList();
    if (matches.isNotEmpty) {
      final labels = matches
          .map((match) {
            final digits = match.group(0)!.replaceAll(RegExp(r'\s*[pP]?

  /// Displays source formats in uppercase; digits in format names remain Latin.
  static String format(Object? value) {
    return (value?.toString() ?? '').trim().toUpperCase();
  }

  /// Localizes common English duration units and hides missing API values.
  static String duration(Object? value) {
    final raw = (value?.toString() ?? '').trim();
    if (raw.isEmpty ||
        const {'na', 'n/a', 'null', 'none', 'unknown', '-', '--'}
            .contains(raw.toLowerCase())) {
      return '';
    }

    final normalized = raw
        .replaceAll(
          RegExp(r'\bmin(?:ute)?s?\b', caseSensitive: false),
          'دقیقه',
        )
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();

    if (const {'na', 'n/a', 'null', 'none', 'unknown'}
        .contains(normalized.toLowerCase())) {
      return '';
    }
    return digits(normalized);
  }
}
, caseSensitive: false), '');
            return '${digits}P';
          })
          .toList();
      return labels.join(' و ');
    }

    return raw.replaceAll(RegExp(r'\s*(?:\.{1,}|…|،|,)\s*'), ' و ');
  }

  /// Displays source formats in uppercase; digits in format names remain Latin.
  static String format(Object? value) {
    return (value?.toString() ?? '').trim().toUpperCase();
  }

  /// Localizes common English duration units and hides missing API values.
  static String duration(Object? value) {
    final raw = (value?.toString() ?? '').trim();
    if (raw.isEmpty ||
        const {'na', 'n/a', 'null', 'none', 'unknown', '-', '--'}
            .contains(raw.toLowerCase())) {
      return '';
    }

    final normalized = raw
        .replaceAll(
          RegExp(r'\bmin(?:ute)?s?\b', caseSensitive: false),
          'دقیقه',
        )
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();

    if (const {'na', 'n/a', 'null', 'none', 'unknown'}
        .contains(normalized.toLowerCase())) {
      return '';
    }
    return digits(normalized);
  }
}
