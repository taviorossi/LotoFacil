import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest_all.dart' as tz;
import 'dart:async';
import '../l10n/app_localizations.dart';
import '../models/game.dart';
import '../models/lottery_result.dart';
import 'locale_preference.dart';

/// Serviço para gerenciar notificações locais
class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  // IDs de notificações. Reminders use their own range (base + weekday) so
  // they never collide with the one-off notifications.
  static const int _newResultNotificationId = 1002;
  static const int _prizeNotificationId = 1003;
  static const int _reminderIdBase = 2000;

  /// Reminder IDs used by older versions (1001 + Mon/Wed/Fri).
  static const List<int> _legacyReminderIds = [1002, 1004, 1006];
  static const String _legacyRemindersClearedKey = 'notifications_legacy_reminders_cleared';

  /// Lotofácil draws run Monday to Saturday.
  static const List<int> drawWeekdays = [
    DateTime.monday,
    DateTime.tuesday,
    DateTime.wednesday,
    DateTime.thursday,
    DateTime.friday,
    DateTime.saturday,
  ];

  /// Notification payloads: which tab a tap should open.
  static const String payloadGames = 'games';
  static const String payloadHome = 'home';

  final StreamController<String> _taps = StreamController<String>.broadcast();

  /// Payloads of notifications tapped while the app is running.
  Stream<String> get taps => _taps.stream;

  // Chaves para SharedPreferences
  static const String _enabledKey = 'notifications_enabled';
  static const String _reminderEnabledKey = 'notifications_reminder_enabled';
  static const String _newResultEnabledKey = 'notifications_new_result_enabled';
  static const String _prizeEnabledKey = 'notifications_prize_enabled';
  static const String _reminderTimeKey = 'notifications_reminder_time';
  static const String _lastNotifiedContestKey = 'last_notified_contest';

  /// Inicializa o serviço de notificações. Does not ask for permission;
  /// that happens when the user turns notifications on
  /// ([requestPermission]) so startup is never blocked by a system dialog.
  Future<bool> initialize() async {
    if (_initialized) return true;

    try {
      tz.initializeTimeZones();
      tz.setLocalLocation(_deviceLocation());

      const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
      const iosSettings = DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      );
      const initSettings = InitializationSettings(
        android: androidSettings,
        iOS: iosSettings,
      );

      final initialized = await _notifications.initialize(
        initSettings,
        onDidReceiveNotificationResponse: _onNotificationTapped,
      );

      if (initialized ?? false) {
        _initialized = true;
        await _clearLegacyReminders();
        debugPrint('NotificationService: Inicializado com sucesso');
      }

      return initialized ?? false;
    } catch (e) {
      debugPrint('NotificationService: Erro ao inicializar: $e');
      return false;
    }
  }

  /// Fixed-offset zone matching the device clock, so reminders fire at the
  /// user's local time wherever they are. Brazil has no DST, so a fixed
  /// offset is exact there; elsewhere it is right until the next DST change
  /// (reminders are rescheduled whenever settings change).
  tz.Location _deviceLocation() {
    final offset = DateTime.now().timeZoneOffset;
    if (offset.inMinutes % 60 == 0) {
      final hours = offset.inHours;
      // IANA "Etc/GMT" names use inverted signs: UTC-3 is "Etc/GMT+3".
      final name = hours == 0
          ? 'Etc/GMT'
          : 'Etc/GMT${hours > 0 ? '-' : '+'}${hours.abs()}';
      try {
        return tz.getLocation(name);
      } catch (_) {}
    }
    return tz.getLocation('America/Sao_Paulo');
  }

  /// Older versions scheduled Mon/Wed/Fri reminders with IDs that overlap
  /// the new-result ID; cancel them once so they stop firing.
  Future<void> _clearLegacyReminders() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool(_legacyRemindersClearedKey) ?? false) return;
    for (final id in _legacyReminderIds) {
      await _notifications.cancel(id);
    }
    await prefs.setBool(_legacyRemindersClearedKey, true);
    if (await isEnabled() && await isReminderEnabled()) {
      await scheduleContestReminder();
    }
  }

  AndroidFlutterLocalNotificationsPlugin? get _android =>
      _notifications.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();

  /// Asks for the Android 13+ notification permission. Returns whether
  /// notifications can be shown.
  Future<bool> requestPermission() async {
    try {
      final android = _android;
      if (android == null) return true;
      if (await android.areNotificationsEnabled() ?? false) return true;
      return await android.requestNotificationsPermission() ?? false;
    } catch (e) {
      debugPrint('NotificationService: Erro ao solicitar permissões: $e');
      return false;
    }
  }

  /// Whether the system currently allows this app to show notifications.
  Future<bool> systemAllowsNotifications() async {
    try {
      return await _android?.areNotificationsEnabled() ?? true;
    } catch (_) {
      return true;
    }
  }

  void _onNotificationTapped(NotificationResponse response) {
    final payload = response.payload;
    if (payload != null) _taps.add(payload);
  }

  /// Payload of the notification that launched the app, if any.
  Future<String?> launchPayload() async {
    try {
      final details = await _notifications.getNotificationAppLaunchDetails();
      if (details?.didNotificationLaunchApp ?? false) {
        return details!.notificationResponse?.payload;
      }
    } catch (e) {
      debugPrint('NotificationService: Erro ao ler notificação de abertura: $e');
    }
    return null;
  }

  Future<AppLocalizations> _strings() async =>
      lookupAppLocalizations(await LocalePreference.load());

  /// Verifica se as notificações estão habilitadas
  Future<bool> isEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_enabledKey) ?? true; // Padrão: habilitado
  }

  /// Define se as notificações estão habilitadas
  Future<void> setEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_enabledKey, enabled);

    if (enabled) {
      // Bring back reminders that were cancelled when notifications went off.
      await scheduleContestReminder();
    } else {
      await cancelAll();
    }
  }

  /// Verifica se lembretes de sorteios estão habilitados
  Future<bool> isReminderEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_reminderEnabledKey) ?? false;
  }

  /// Define se lembretes de sorteios estão habilitados
  Future<void> setReminderEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_reminderEnabledKey, enabled);

    if (enabled) {
      await scheduleContestReminder();
    } else {
      await cancelReminders();
    }
  }

  /// Verifica se notificações de novos resultados estão habilitadas
  Future<bool> isNewResultEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_newResultEnabledKey) ?? true;
  }

  /// Define se notificações de novos resultados estão habilitadas
  Future<void> setNewResultEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_newResultEnabledKey, enabled);
  }

  /// Verifica se notificações de prêmios estão habilitadas
  Future<bool> isPrizeEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_prizeEnabledKey) ?? true;
  }

  /// Define se notificações de prêmios estão habilitadas
  Future<void> setPrizeEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_prizeEnabledKey, enabled);
  }

  /// Obtém o horário do lembrete (hora do dia em minutos desde meia-noite)
  Future<int> getReminderTime() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_reminderTimeKey) ?? 660; // Padrão: 11:00 (660 minutos)
  }

  /// Define o horário do lembrete (hora do dia em minutos desde meia-noite)
  Future<void> setReminderTime(int minutes) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_reminderTimeKey, minutes);

    // Reagenda o lembrete com o novo horário
    if (await isReminderEnabled()) {
      await scheduleContestReminder();
    }
  }

  /// Agenda um lembrete semanal para cada dia de sorteio (segunda a sábado).
  Future<void> scheduleContestReminder() async {
    if (!await isEnabled() || !await isReminderEnabled()) {
      return;
    }

    try {
      final reminderTime = await getReminderTime();
      final hour = reminderTime ~/ 60;
      final minute = reminderTime % 60;
      final l10n = await _strings();

      await cancelReminders();

      final details = NotificationDetails(
        android: AndroidNotificationDetails(
          'contest_reminders',
          l10n.contestReminders,
          channelDescription: l10n.contestRemindersDescription,
          importance: Importance.high,
          priority: Priority.high,
          enableVibration: true,
          playSound: true,
        ),
        iOS: const DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      );

      for (final weekday in drawWeekdays) {
        await _notifications.zonedSchedule(
          _reminderIdBase + weekday,
          l10n.contestReminderTitle,
          l10n.contestReminderBody,
          nextInstanceOf(weekday, hour, minute, tz.TZDateTime.now(tz.local)),
          details,
          payload: payloadHome,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
          matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
        );
      }

      debugPrint('NotificationService: Lembretes agendados');
    } catch (e) {
      debugPrint('NotificationService: Erro ao agendar lembrete: $e');
    }
  }

  /// First moment at or after [now] that falls on [weekday] at hour:minute.
  @visibleForTesting
  static tz.TZDateTime nextInstanceOf(
      int weekday, int hour, int minute, tz.TZDateTime now) {
    var scheduled = tz.TZDateTime(
        now.location, now.year, now.month, now.day, hour, minute);
    while (scheduled.weekday != weekday || scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    return scheduled;
  }

  /// Notifica sobre novo resultado disponível
  Future<void> notifyNewResult(LotteryResult result) async {
    if (!await isEnabled() || !await isNewResultEnabled()) {
      return;
    }

    // Verifica se já notificou sobre este concurso
    final prefs = await SharedPreferences.getInstance();
    final lastNotified = prefs.getInt(_lastNotifiedContestKey) ?? 0;

    if (result.number <= lastNotified) {
      return; // Já notificou sobre este concurso
    }

    try {
      final l10n = await _strings();
      final numbers =
          result.drawnNumbers.map((n) => n.toString().padLeft(2, '0')).join(' ');
      final details = NotificationDetails(
        android: AndroidNotificationDetails(
          'new_results',
          l10n.newResults,
          channelDescription: l10n.newResultsDescription,
          importance: Importance.high,
          priority: Priority.high,
          enableVibration: true,
          playSound: true,
          styleInformation: BigTextStyleInformation('${l10n.newResultBody}\n$numbers'),
        ),
        iOS: const DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      );

      await _notifications.show(
        _newResultNotificationId,
        l10n.newResultTitle(result.number),
        l10n.newResultBody,
        details,
        payload: payloadGames,
      );

      await prefs.setInt(_lastNotifiedContestKey, result.number);

      debugPrint('NotificationService: Notificação de novo resultado enviada');
    } catch (e) {
      debugPrint('NotificationService: Erro ao notificar novo resultado: $e');
    }
  }

  /// Notifica sobre jogos premiados
  Future<void> notifyPrize(List<Game> prizeGames, LotteryResult result) async {
    if (!await isEnabled() || !await isPrizeEnabled() || prizeGames.isEmpty) {
      return;
    }

    try {
      final l10n = await _strings();
      final prizeCount = prizeGames.length;
      final bestMatch = prizeGames
          .map((g) => g.matchesCount ?? 0)
          .reduce((a, b) => a > b ? a : b);

      final title = l10n.prizeTitle;
      final body = prizeCount == 1
          ? l10n.prizeBodySingle(bestMatch, result.number)
          : l10n.prizeBodyMultiple(prizeCount, result.number, bestMatch);

      final details = NotificationDetails(
        android: AndroidNotificationDetails(
          'prizes',
          l10n.prizeNotifications,
          channelDescription: l10n.prizeNotificationsDescription,
          importance: Importance.max,
          priority: Priority.max,
          enableVibration: true,
          playSound: true,
          styleInformation: BigTextStyleInformation(body),
        ),
        iOS: const DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
          interruptionLevel: InterruptionLevel.critical,
        ),
      );

      await _notifications.show(
        _prizeNotificationId,
        title,
        body,
        details,
        payload: payloadGames,
      );

      debugPrint('NotificationService: Notificação de prêmio enviada');
    } catch (e) {
      debugPrint('NotificationService: Erro ao notificar prêmio: $e');
    }
  }

  /// Cancela todas as notificações
  Future<void> cancelAll() async {
    await _notifications.cancelAll();
    debugPrint('NotificationService: Todas as notificações canceladas');
  }

  /// Cancela notificações de lembrete
  Future<void> cancelReminders() async {
    for (final weekday in drawWeekdays) {
      await _notifications.cancel(_reminderIdBase + weekday);
    }
  }
}
