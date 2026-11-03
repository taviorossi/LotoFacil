import 'package:flutter/foundation.dart';
import '../services/notification_service.dart';

/// Provider para gerenciar configurações de notificações
class NotificationProvider with ChangeNotifier {
  final NotificationService _notificationService = NotificationService();

  bool _enabled = true;
  bool _systemAllowed = true;
  bool _reminderEnabled = false;
  bool _newResultEnabled = true;
  bool _prizeEnabled = true;
  int _reminderTime = 660; // 11:00 (padrão)

  /// On only when the user enabled it AND the system allows notifications
  /// (Android 13+ permission), so switches never show "on" while blocked.
  bool get enabled => _enabled && _systemAllowed;

  /// False when Android blocks this app's notifications.
  bool get systemAllowed => _systemAllowed;
  bool get reminderEnabled => _reminderEnabled;
  bool get newResultEnabled => _newResultEnabled;
  bool get prizeEnabled => _prizeEnabled;
  int get reminderTime => _reminderTime;

  /// Carrega as configurações salvas
  Future<void> loadSettings() async {
    _enabled = await _notificationService.isEnabled();
    _systemAllowed = await _notificationService.systemAllowsNotifications();
    _reminderEnabled = await _notificationService.isReminderEnabled();
    _newResultEnabled = await _notificationService.isNewResultEnabled();
    _prizeEnabled = await _notificationService.isPrizeEnabled();
    _reminderTime = await _notificationService.getReminderTime();
    notifyListeners();
  }

  /// Asks for the system permission when turning something on. Returns
  /// false (and changes nothing) if the user denies it.
  Future<bool> _ensurePermission(bool enabling) async {
    if (!enabling) return true;
    _systemAllowed = await _notificationService.requestPermission();
    if (!_systemAllowed) notifyListeners();
    return _systemAllowed;
  }

  /// Habilita ou desabilita notificações. Returns false if permission was denied.
  Future<bool> setEnabled(bool enabled) async {
    if (!await _ensurePermission(enabled)) return false;
    _enabled = enabled;
    await _notificationService.setEnabled(enabled);
    notifyListeners();
    return true;
  }

  /// Habilita ou desabilita lembretes de sorteios
  Future<bool> setReminderEnabled(bool enabled) async {
    if (!await _ensurePermission(enabled)) return false;
    _reminderEnabled = enabled;
    await _notificationService.setReminderEnabled(enabled);
    notifyListeners();
    return true;
  }

  /// Habilita ou desabilita notificações de novos resultados
  Future<bool> setNewResultEnabled(bool enabled) async {
    if (!await _ensurePermission(enabled)) return false;
    _newResultEnabled = enabled;
    await _notificationService.setNewResultEnabled(enabled);
    notifyListeners();
    return true;
  }

  /// Habilita ou desabilita notificações de prêmios
  Future<bool> setPrizeEnabled(bool enabled) async {
    if (!await _ensurePermission(enabled)) return false;
    _prizeEnabled = enabled;
    await _notificationService.setPrizeEnabled(enabled);
    notifyListeners();
    return true;
  }

  /// Define o horário do lembrete (minutos desde meia-noite)
  Future<void> setReminderTime(int minutes) async {
    _reminderTime = minutes;
    await _notificationService.setReminderTime(minutes);
    notifyListeners();
  }

  /// Converte minutos em string de horário (HH:mm)
  String getReminderTimeString() {
    final hour = _reminderTime ~/ 60;
    final minute = _reminderTime % 60;
    return '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';
  }
}
