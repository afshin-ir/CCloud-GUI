/// Helpers for Persian presentation. Keep API values and stored data unchanged.
class PersianText {
  static const _digits = <String>['۰','۱','۲','۳','۴','۵','۶','۷','۸','۹'];

  static String digits(Object? value) {
    return (value?.toString() ?? '').replaceAllMapped(
      RegExp(r'[0-9]'),
      (match) => _digits[int.parse(match.group(0)!)],
    );
  }
}
