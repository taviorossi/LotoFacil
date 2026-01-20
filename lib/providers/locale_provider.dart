import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocaleProvider with ChangeNotifier {
  static const String _localeKey = 'locale_preference';
  Locale _locale = const Locale('pt');

  Locale get locale => _locale;

  LocaleProvider() {
    _loadLocalePreference();
  }

  Future<void> _loadLocalePreference() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final localeString = prefs.getString(_localeKey);
      if (localeString != null) {
        _locale = Locale(localeString);
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Erro ao carregar preferência de idioma: $e');
    }
  }

  Future<void> setLocale(Locale locale) async {
    if (_locale == locale) return;
    _locale = locale;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_localeKey, locale.languageCode);
    } catch (e) {
      debugPrint('Erro ao salvar preferência de idioma: $e');
    }
  }

  void setLocaleFromCode(String code) {
    setLocale(Locale(code));
  }
}
