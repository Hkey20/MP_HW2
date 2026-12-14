import 'package:shamsi_date/shamsi_date.dart';

abstract final class PersianUtils {
  static const List<String> _farsiDigits = [
    '۰',
    '۱',
    '۲',
    '۳',
    '۴',
    '۵',
    '۶',
    '۷',
    '۸',
    '۹',
  ];

  static const List<String> weekDays = [
    'شنبه',
    'یکشنبه',
    'دوشنبه',
    'سه‌شنبه',
    'چهارشنبه',
    'پنجشنبه',
    'جمعه',
  ];

  static const List<String> shortWeekDays = [
    'ش',
    'ی',
    'د',
    'س',
    'چ',
    'پ',
    'ج',
  ];

  static const List<String> jalaliMonths = [
    'فروردین',
    'اردیبهشت',
    'خرداد',
    'تیر',
    'مرداد',
    'شهریور',
    'مهر',
    'آبان',
    'آذر',
    'دی',
    'بهمن',
    'اسفند',
  ];

  static String toPersianDigits(Object input) {
    var text = input.toString();
    for (var i = 0; i < 10; i++) {
      text = text.replaceAll(i.toString(), _farsiDigits[i]);
    }
    return text;
  }

  static String formatJalaliDate(DateTime date, {bool includeWeekday = true}) {
    final j = Jalali.fromDateTime(date);
    final day = toPersianDigits(j.day);
    final month = jalaliMonths[j.month - 1];
    final year = toPersianDigits(j.year);
    if (!includeWeekday) {
      return '$day $month $year';
    }
    final weekday = weekDays[j.weekDay - 1];
    return '$weekday $day $month $year';
  }

  static String formatShortJalali(DateTime date) {
    final j = Jalali.fromDateTime(date);
    return '${toPersianDigits(j.day)} ${jalaliMonths[j.month - 1]}';
  }

  static String formatTimeRange(String start, String end) {
    return '${toPersianDigits(start)} - ${toPersianDigits(end)}';
  }

  static int dayOfWeekPersian(DateTime date) {
    return Jalali.fromDateTime(date).weekDay; // 1 = Saturday .. 7 = Friday
  }

  static int timeToMinutes(String hhmm) {
    final parts = hhmm.split(':');
    if (parts.length != 2) return 0;
    final h = int.tryParse(parts[0]) ?? 0;
    final m = int.tryParse(parts[1]) ?? 0;
    return h * 60 + m;
  }
}
