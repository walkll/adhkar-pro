import 'package:hijri/hijri_calendar.dart';

/// Converts Western ASCII digits (`0-9`) to Arabic-Indic digits (`٠-٩`).
String toArabicIndicNumerals(String input) {
  const western = <String>['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'];
  const arabic = <String>['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
  var output = input;
  for (var i = 0; i < western.length; i++) {
    output = output.replaceAll(western[i], arabic[i]);
  }
  return output;
}

const List<String> _kHijriMonthsAr = <String>[
  'محرم',
  'صفر',
  'ربيع الأول',
  'ربيع الآخر',
  'جمادى الأولى',
  'جمادى الآخرة',
  'رجب',
  'شعبان',
  'رمضان',
  'شوال',
  'ذو القعدة',
  'ذو الحجة',
];

const List<String> _kGregorianMonthsAr = <String>[
  'يناير',
  'فبراير',
  'مارس',
  'أبريل',
  'مايو',
  'يونيو',
  'يوليو',
  'أغسطس',
  'سبتمبر',
  'أكتوبر',
  'نوفمبر',
  'ديسمبر',
];

/// Returns today's Hijri date formatted in Arabic with Arabic-Indic numerals,
/// e.g. `"١٥ جمادى الآخرة ١٤٤٦"`.
String getHijriDate([DateTime? date]) {
  final target = date ?? DateTime.now();
  final hijri = HijriCalendar.fromDate(target);
  final monthIndex = (hijri.hMonth - 1).clamp(0, _kHijriMonthsAr.length - 1);
  final raw = '${hijri.hDay} ${_kHijriMonthsAr[monthIndex]} ${hijri.hYear}';
  return toArabicIndicNumerals(raw);
}

/// Returns today's Gregorian date formatted in Arabic with Arabic-Indic
/// numerals, e.g. `"٢٢ ديسمبر ٢٠٢٦"`.
String getGregorianArabicDate([DateTime? date]) {
  final target = date ?? DateTime.now();
  final monthIndex = (target.month - 1).clamp(0, _kGregorianMonthsAr.length - 1);
  final raw = '${target.day} ${_kGregorianMonthsAr[monthIndex]} ${target.year}';
  return toArabicIndicNumerals(raw);
}
