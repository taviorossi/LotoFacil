import 'dart:ui';

import 'package:shared_preferences/shared_preferences.dart';

/// Stored UI language, shared by [LocaleProvider] and code without a
/// BuildContext (e.g. notifications).
class LocalePreference {
  static const String key = 'locale_preference';
  static const List<String> supported = ['pt', 'en', 'es'];

  /// The saved language, else the device language when supported, else pt.
  static Future<Locale> load() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(key);
    if (saved != null && supported.contains(saved)) return Locale(saved);
    final device = PlatformDispatcher.instance.locale.languageCode;
    return Locale(supported.contains(device) ? device : 'pt');
  }

  static Future<void> save(Locale locale) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, locale.languageCode);
  }
}
