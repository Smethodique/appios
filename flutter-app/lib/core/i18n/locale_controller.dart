// Nassreddin — new file. The app language (French or Arabic), chosen from the
// switch on the login screen or in Profil, remembered on this device.
//
// MaterialApp listens to [LocaleController.instance]: switching to Arabic
// sets the locale to `ar`, which also turns every screen right-to-left.
// Texts come from lib/l10n/app_fr.arb and app_ar.arb (flutter gen-l10n).

import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocaleController extends ChangeNotifier {
  LocaleController._();
  static final LocaleController instance = LocaleController._();

  static const String _key = 'app_locale_v1';
  static const Locale french = Locale('fr');
  static const Locale arabic = Locale('ar');
  static const List<Locale> supported = [french, arabic];

  Locale _locale = french;

  Locale get locale => _locale;
  bool get isArabic => _locale.languageCode == 'ar';

  /// Reads the saved choice. Runs once from main() before runApp, so the first
  /// frame is already in the right language and direction.
  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final code = prefs.getString(_key);
      if (code == 'ar') _locale = arabic;
    } catch (_) {
      // French stays the default if storage cannot be read.
    }
  }

  Future<void> setLocale(Locale locale) async {
    if (locale.languageCode == _locale.languageCode) return;
    _locale = locale;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_key, locale.languageCode);
    } catch (_) {
      // The in-memory choice still holds for this session.
    }
  }
}
