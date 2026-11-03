import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The user's optional monthly spending limit (spending itself is derived
/// from the played games, see [Spending]).
class SpendingProvider with ChangeNotifier {
  static const String _limitKey = 'spending_monthly_limit';

  double? _monthlyLimit;
  double? get monthlyLimit => _monthlyLimit;

  /// Set when the limit changes before the stored value has loaded, so the
  /// load doesn't overwrite the newer value.
  bool _changed = false;

  SpendingProvider() {
    _load();
  }

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (_changed) return;
      _monthlyLimit = prefs.getDouble(_limitKey);
      notifyListeners();
    } catch (e) {
      debugPrint('Erro ao carregar limite de gastos: $e');
    }
  }

  /// Null or non-positive removes the limit.
  Future<void> setMonthlyLimit(double? value) async {
    _changed = true;
    _monthlyLimit = value != null && value > 0 ? value : null;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      if (_monthlyLimit == null) {
        await prefs.remove(_limitKey);
      } else {
        await prefs.setDouble(_limitKey, _monthlyLimit!);
      }
    } catch (e) {
      debugPrint('Erro ao salvar limite de gastos: $e');
    }
  }
}
