// Nassreddin — short day/month names for the selected language (Dec 2026).
// Arabic uses the month names common in Middle-East apps (يناير … ديسمبر).

import 'package:medcin_app/core/i18n/locale_controller.dart';

class AppDates {
  AppDates._();

  static const _frDays = ['', 'lun.', 'mar.', 'mer.', 'jeu.', 'ven.', 'sam.', 'dim.'];
  static const _arDays = ['', 'الإثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة', 'السبت', 'الأحد'];

  static const _frMonths = [
    '', 'janv.', 'févr.', 'mars', 'avr.', 'mai', 'juin', 'juil.', 'août', 'sept.', 'oct.', 'nov.', 'déc.'
  ];
  static const _arMonths = [
    '', 'يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو', 'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر'
  ];

  static bool get _ar => LocaleController.instance.isArabic;

  /// Short weekday, 1 = Monday … 7 = Sunday (DateTime.weekday).
  static String weekday(int w) => (_ar ? _arDays : _frDays)[w];

  /// Short month name, 1 … 12.
  static String month(int m) => (_ar ? _arMonths : _frMonths)[m];

  /// "12 mars · 09:30" / "12 مارس · 09:30".
  static String dayMonthTime(DateTime d) {
    final l = d.toLocal();
    return '${l.day} ${month(l.month)} · ${hhmm(l)}';
  }

  static String hhmm(DateTime l) =>
      '${l.hour.toString().padLeft(2, '0')}:${l.minute.toString().padLeft(2, '0')}';
}
