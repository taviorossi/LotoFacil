import 'package:flutter/material.dart';
import '../services/locale_preference.dart';

class LocaleProvider with ChangeNotifier {
  Locale _locale = const Locale('pt');

  Locale get locale => _locale;

  LocaleProvider() {
    _loadLocalePreference();
  }

  Future<void> _loadLocalePreference() async {
    try {
      final loaded = await LocalePreference.load();
      if (loaded != _locale) {
        _locale = loaded;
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
      await LocalePreference.save(locale);
    } catch (e) {
      debugPrint('Erro ao salvar preferência de idioma: $e');
    }
  }

  void setLocaleFromCode(String code) {
    setLocale(Locale(code));
  }
}
