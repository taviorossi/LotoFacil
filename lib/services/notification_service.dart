import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest_all.dart' as tz;
import 'dart:async';
import 'dart:io';
import '../models/game.dart';
import '../models/lottery_result.dart';

/// Serviço para gerenciar notificações locais
class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  // IDs de notificações
  static const int _reminderNotificationId = 1001;
  static const int _newResultNotificationId = 1002;
  static const int _prizeNotificationId = 1003;

  // Chaves para SharedPreferences
  static const String _enabledKey = 'notifications_enabled';
  static const String _reminderEnabledKey = 'notifications_reminder_enabled';
  static const String _newResultEnabledKey = 'notifications_new_result_enabled';
  static const String _prizeEnabledKey = 'notifications_prize_enabled';
  static const String _reminderTimeKey = 'notifications_reminder_time';
  static const String _lastNotifiedContestKey = 'last_notified_contest';

  /// Inicializa o serviço de notificações
  Future<bool> initialize() async {
    if (_initialized) return true;

    try {
      // Inicializa timezone
      tz.initializeTimeZones();
      if (Platform.isAndroid || Platform.isIOS) {
        final String timeZoneName = await _getLocalTimeZone();
        tz.setLocalLocation(tz.getLocation(timeZoneName));
      } else {
        tz.setLocalLocation(tz.getLocation('America/Sao_Paulo'));
      }

      // Configuração Android
      const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');

      // Configuração iOS
      const iosSettings = DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      );

      // Configuração inicial
      const initSettings = InitializationSettings(
        android: androidSettings,
        iOS: iosSettings,
      );

      // Inicializa o plugin
      final initialized = await _notifications.initialize(
        initSettings,
        onDidReceiveNotificationResponse: _onNotificationTapped,
      );

      if (initialized ?? false) {
        _initialized = true;

        // Solicita permissões no Android 13+
        if (defaultTargetPlatform == TargetPlatform.android) {
          await _requestAndroidPermissions();
        }

        debugPrint('NotificationService: Inicializado com sucesso');
      }

      return initialized ?? false;
    } catch (e) {
      debugPrint('NotificationService: Erro ao inicializar: $e');
      return false;
    }
  }

  /// Obtém o timezone local do dispositivo
  Future<String> _getLocalTimeZone() async {
    try {
      // Para Android e iOS, usa o timezone local que já foi configurado pelo sistema
      // Retorna o nome padrão do Brasil
      return 'America/Sao_Paulo';
    } catch (e) {
      debugPrint('NotificationService: Erro ao obter timezone: $e');
      return 'America/Sao_Paulo'; // Fallback para Brasil
    }
  }

  /// Solicita permissões no Android 13+
  Future<void> _requestAndroidPermissions() async {
    try {
      final androidPlugin = _notifications.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      if (androidPlugin != null) {
        await androidPlugin.requestNotificationsPermission();
      }
    } catch (e) {
      debugPrint('NotificationService: Erro ao solicitar permissões: $e');
    }
  }

  /// Callback quando uma notificação é tocada
  void _onNotificationTapped(NotificationResponse response) {
    debugPrint('NotificationService: Notificação tocada: ${response.id}');
  }

  /// Verifica se as notificações estão habilitadas
  Future<bool> isEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_enabledKey) ?? true; // Padrão: habilitado
  }

  /// Define se as notificações estão habilitadas
  Future<void> setEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_enabledKey, enabled);
    
    if (!enabled) {
      // Cancela todas as notificações quando desabilita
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
      // Agenda o lembrete quando habilitado
      await scheduleContestReminder();
    } else {
      // Cancela o lembrete quando desabilitado
      await _notifications.cancel(_reminderNotificationId);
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

  /// Agenda lembrete de sorteio (Lotofácil geralmente ocorre às segundas, quartas e sextas)
  Future<void> scheduleContestReminder() async {
    if (!await isEnabled() || !await isReminderEnabled()) {
      return;
    }

    try {
      final reminderTime = await getReminderTime();
      final hour = reminderTime ~/ 60;
      final minute = reminderTime % 60;

      // Cancela lembrete anterior
      await _notifications.cancel(_reminderNotificationId);

      // Agenda para segunda, quarta e sexta
      final weekdays = [DateTime.monday, DateTime.wednesday, DateTime.friday];

      for (final weekday in weekdays) {
        final androidDetails = AndroidNotificationDetails(
          'contest_reminders',
          'Lembretes de Sorteios',
          channelDescription: 'Notificações para lembrar dos sorteios da Lotofácil',
          importance: Importance.high,
          priority: Priority.high,
          enableVibration: true,
          playSound: true,
        );

        const iosDetails = DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        );

        final details = NotificationDetails(
          android: androidDetails,
          iOS: iosDetails,
        );

        await _notifications.zonedSchedule(
          _reminderNotificationId + weekday,
          'Lembrete de Sorteio',
          'Hoje tem sorteio da Lotofácil! Não esqueça de apostar.',
          _nextInstanceOfDayOfWeek(weekday, hour, minute),
          details,
          androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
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

  /// Calcula o próximo horário para um dia da semana específico
  tz.TZDateTime _nextInstanceOfDayOfWeek(int weekday, int hour, int minute) {
    final now = tz.TZDateTime.now(tz.local);
    var scheduledDate = tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);
    
    // Se já passou hoje, agenda para a próxima ocorrência
    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 7));
    }
    
    // Ajusta para o dia da semana correto
    while (scheduledDate.weekday != weekday) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }
    
    return scheduledDate;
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
      final androidDetails = AndroidNotificationDetails(
        'new_results',
        'Novos Resultados',
        channelDescription: 'Notificações quando novos resultados estão disponíveis',
        importance: Importance.high,
        priority: Priority.high,
        enableVibration: true,
        playSound: true,
        styleInformation: BigTextStyleInformation(
          'Concurso ${result.number} realizado!\n'
          'Números: ${result.drawnNumbers.map((n) => n.toString().padLeft(2, '0')).join(' ')}',
        ),
      );

      const iosDetails = DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      );

      final details = NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      );

      await _notifications.show(
        _newResultNotificationId,
        'Novo Resultado - Concurso ${result.number}',
        'Confira os números sorteados',
        details,
      );

      // Salva o número do concurso notificado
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
      final prizeCount = prizeGames.length;
      final bestMatch = prizeGames
          .map((g) => g.matchesCount ?? 0)
          .reduce((a, b) => a > b ? a : b);

      String title;
      String body;

      if (prizeCount == 1) {
        title = 'Parabéns! Você ganhou!';
        body =
            'Um de seus jogos teve $bestMatch acertos no concurso ${result.number}!';
      } else {
        title = 'Parabéns! Você ganhou!';
        body =
            '$prizeCount de seus jogos tiveram acertos no concurso ${result.number}! Melhor: $bestMatch acertos.';
      }

      final androidDetails = AndroidNotificationDetails(
        'prizes',
        'Jogos Premiados',
        channelDescription: 'Notificações quando seus jogos são premiados',
        importance: Importance.max,
        priority: Priority.max,
        enableVibration: true,
        playSound: true,
        styleInformation: BigTextStyleInformation(body),
      );

      const iosDetails = DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
        interruptionLevel: InterruptionLevel.critical,
      );

      final details = NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      );

      await _notifications.show(
        _prizeNotificationId,
        title,
        body,
        details,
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
    final weekdays = [DateTime.monday, DateTime.wednesday, DateTime.friday];
    for (final weekday in weekdays) {
      await _notifications.cancel(_reminderNotificationId + weekday);
    }
  }
}
