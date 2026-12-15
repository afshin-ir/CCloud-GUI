class PersianText {
  static const _digits = <String>[
    '۰', '۱', '۲', '۳', '۴', '۵', '۶', '۷', '۸', '۹',
  ];

  static String digits(Object? value) => (value?.toString() ?? '').replaceAllMapped(
    RegExp(r'[0-9]'),
    (match) => _digits[int.parse(match.group(0)!)],
  );

  static String _latinDigits(String value) {
    const persian = '۰۱۲۳۴۵۶۷۸۹';
    const latin = '0123456789';
    for (var i = 0; i < persian.length; i++) {
      value = value.replaceAll(persian[i], latin[i]);
    }
    return value;
  }

  static String description(Object? value) {
    final normalized = digits(value)
        .replaceAll(RegExp(r'[ \t\u00A0]*,'), '،')
        .replaceAll('نام پارسی:', 'نام فارسی:')
        .replaceAll('پارسی', 'فارسی')
        .replaceAll(RegExp(r'\bmkv\b', caseSensitive: false), 'MKV');

    const hiddenLabels = [
      'نام اصلی', 'Original Name', 'نام فارسی', 'نام پارسی',
      'ژانر', 'ژانرها', 'محصول', 'کشور', 'کشور سازنده',
      'تاریخ انتشار', 'تاریخ عرضه', 'Release Date',
      'زبان', 'زبان اصلی', 'Language', 'فرمت', 'Format',
      'کیفیت', 'Quality', 'حجم', 'اندازه فایل', 'حجم فایل', 'Size',
      'کارگردان', 'Director', 'ستارگان', 'بازیگران', 'Stars', 'Cast',
      'رده سنی', 'رده‌بندی سنی', 'محدودیت سنی', 'Age Rating',
      'امتیاز فیلم', 'امتیاز', 'IMDb', 'IMDB', 'Rating',
    ];
    final hiddenPattern = RegExp(
      r'^\s*(?:' + hiddenLabels.map(RegExp.escape).join('|') + r')\s*[:：]',
      caseSensitive: false,
    );
    return normalized.split('\n').where((line) => !hiddenPattern.hasMatch(line.trim())).join('\n').trim();
  }

  static String quality(Object? value) {
    final raw = _latinDigits((value?.toString() ?? '').trim());
    if (raw.isEmpty) return '';
    final matches = RegExp(r'\d+\s*[pP]?').allMatches(raw).toList();
    if (matches.isNotEmpty) {
      final labels = matches.map((match) {
        final number = match.group(0)!.replaceAll(RegExp(r'\s*[pP]?$', caseSensitive: false), '');
        return '\${number}P';
      }).toList();
      return labels.join(' و ');
    }
    return raw.replaceAll(RegExp(r'\s*(?:\.{1,}|…|،|,)\s*'), ' و ');
  }

  static String format(Object? value) => (value?.toString() ?? '').trim().toUpperCase();

  static String duration(Object? value) {
    final raw = (value?.toString() ?? '').trim();
    if (raw.isEmpty || const {'na', 'n/a', 'null', 'none', 'unknown', '-', '--'}.contains(raw.toLowerCase())) return '';
    final normalized = raw
        .replaceAll(RegExp(r'\bmin(?:ute)?s?\b', caseSensitive: false), 'دقیقه')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    if (const {'na', 'n/a', 'null', 'none', 'unknown'}.contains(normalized.toLowerCase())) return '';
    return digits(normalized);
  }
}
