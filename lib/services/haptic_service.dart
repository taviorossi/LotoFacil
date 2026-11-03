import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HapticService {
  static final ValueNotifier<bool> _enabledNotifier = ValueNotifier<bool>(true);
  static bool _hydrated = false;

  static bool get _enabled => _enabledNotifier.value;
  static bool get enabled => _enabled;

  /// Listen to keep every vibration switch in sync (More tab and Settings).
  static ValueListenable<bool> get enabledListenable => _enabledNotifier;

  /// Loads the persisted preference once; safe to call repeatedly.
  static Future<void> hydrate() async {
    if (_hydrated) return;
    _hydrated = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      _enabledNotifier.value = prefs.getBool('haptic_enabled') ?? true;
    } catch (_) {/* keep default */}
  }

  static Future<void> setEnabled(bool value) async {
    _enabledNotifier.value = value;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('haptic_enabled', value);
    } catch (_) {/* ignore */}
  }

  static Future<void> lightImpact() async {
    if (!_enabled) return;
    await HapticFeedback.lightImpact();
  }

  static Future<void> mediumImpact() async {
    if (!_enabled) return;
    await HapticFeedback.mediumImpact();
  }

  static Future<void> heavyImpact() async {
    if (!_enabled) return;
    await HapticFeedback.heavyImpact();
  }

  static Future<void> selectionClick() async {
    if (!_enabled) return;
    await HapticFeedback.selectionClick();
  }

  static Future<void> vibrate() async {
    if (!_enabled) return;
    await HapticFeedback.vibrate();
  }
}
