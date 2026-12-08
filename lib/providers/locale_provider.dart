import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocaleProvider extends ChangeNotifier {
  Locale _locale = _browserLocale();

  Locale get locale => _locale;

  LocaleProvider() {
    _loadLocale();
  }

  /// Uses the browser/system language on first launch.
  ///
  /// Only Arabic and English are supported; anything else falls back to Arabic.
  static Locale _browserLocale() {
    for (final locale in WidgetsBinding.instance.platformDispatcher.locales) {
      if (locale.languageCode == 'en' || locale.languageCode == 'ar') {
        return Locale(locale.languageCode, '');
      }
    }
    return const Locale('ar', '');
  }

  Future<void> _loadLocale() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString('language_code');
    // An explicit choice wins; otherwise keep following the browser language.
    _locale =
        (saved == 'en' || saved == 'ar') ? Locale(saved!, '') : _browserLocale();
    notifyListeners();
  }

  Future<void> setLocale(Locale locale) async {
    if (!['en', 'ar'].contains(locale.languageCode)) return;

    _locale = locale;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('language_code', locale.languageCode);
  }
}
