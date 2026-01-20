import 'package:flutter/foundation.dart';
import '../services/notification_service.dart';

/// Provider para gerenciar configurações de notificações
class NotificationProvider with ChangeNotifier {
  final NotificationService _notificationService = NotificationService();

  bool _enabled = true;
  bool _reminderEnabled = false;
  bool _newResultEnabled = true;
  bool _prizeEnabled = true;
  int _reminderTime = 660; // 11:00 (padrão)

  bool get enabled => _enabled;
  bool get reminderEnabled => _reminderEnabled;
  bool get newResultEnabled => _newResultEnabled;
  bool get prizeEnabled => _prizeEnabled;
  int get reminderTime => _reminderTime;

  /// Carrega as configurações salvas
  Future<void> loadSettings() async {
    _enabled = await _notificationService.isEnabled();
    _reminderEnabled = await _notificationService.isReminderEnabled();
    _newResultEnabled = await _notificationService.isNewResultEnabled();
    _prizeEnabled = await _notificationService.isPrizeEnabled();
    _reminderTime = await _notificationService.getReminderTime();
    notifyListeners();
  }

  /// Habilita ou desabilita notificações
  Future<void> setEnabled(bool enabled) async {
    _enabled = enabled;
    await _notificationService.setEnabled(enabled);
    notifyListeners();
  }

  /// Habilita ou desabilita lembretes de sorteios
  Future<void> setReminderEnabled(bool enabled) async {
    _reminderEnabled = enabled;
    await _notificationService.setReminderEnabled(enabled);
    notifyListeners();
  }

  /// Habilita ou desabilita notificações de novos resultados
  Future<void> setNewResultEnabled(bool enabled) async {
    _newResultEnabled = enabled;
    await _notificationService.setNewResultEnabled(enabled);
    notifyListeners();
  }

  /// Habilita ou desabilita notificações de prêmios
  Future<void> setPrizeEnabled(bool enabled) async {
    _prizeEnabled = enabled;
    await _notificationService.setPrizeEnabled(enabled);
    notifyListeners();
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
