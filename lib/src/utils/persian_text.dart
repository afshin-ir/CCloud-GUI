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

  /// Keeps technical quality labels in Latin digits while localizing Persian metadata.
  static String description(Object? value) {
    final normalized = digits(value)
        .replaceAll(RegExp(r'[ \\t\\u00A0]*,'), '،')
        .replaceAll('نام پارسی:', 'نام فارسی:')
        .replaceAll('پارسی', 'فارسی')
        .replaceAll(RegExp(r'\\bmkv\\b', caseSensitive: false), 'MKV');

    return normalized.split('\\n').map((line) {
      final trimmed = line.trimLeft();
      if (trimmed.startsWith('کیفیت:')) {
        return line
            .replaceAll('۰', '0').replaceAll('۱', '1')
            .replaceAll('۲', '2').replaceAll('۳', '3')
            .replaceAll('۴', '4').replaceAll('۵', '5')
            .replaceAll('۶', '6').replaceAll('۷', '7')
            .replaceAll('۸', '8').replaceAll('۹', '9')
            .replaceAll(RegExp(r'\\s*(?:\\.{2,}|…|\\.\\.\\.)\\s*'), ' و ');
      }
      if (trimmed.startsWith('حجم:')) {
        return line.replaceAll('+', ' و ');
      }
      return line;
    }).join('\\n');
  }

  /// Formats a source quality with Latin digits and Persian conjunctions.
  static String quality(Object? value) {
    return description(value);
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