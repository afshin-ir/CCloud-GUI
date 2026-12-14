/// Helpers for Persian presentation. Keep API values and stored data unchanged.
class PersianText {
  static const _digits = <String>['۰','۱','۲','۳','۴','۵','۶','۷','۸','۹'];

  static String digits(Object? value) {
    return (value?.toString() ?? '').replaceAllMapped(
      RegExp(r'[0-9]'),
      (match) => _digits[int.parse(match.group(0)!)],
    );
  }

  /// Localizes common English duration units for Persian UI labels.
  static String duration(Object? value) {
    final normalized = (value?.toString() ?? '')
        .replaceAll(
          RegExp(r'\\bmin(?:ute)?s?\\b', caseSensitive: false),
          'دقیقه',
        )
        .replaceAll(RegExp(r'\\s+'), ' ')
        .trim();
    return digits(normalized);
  }
}
