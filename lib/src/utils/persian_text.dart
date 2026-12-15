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

  /// Normalizes punctuation in Persian descriptions while preserving Persian digits.
  static String description(Object? value) {
    return digits(value).replaceAll(RegExp(r'[ \\t\\u00A0]*,'), '،');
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