import 'package:flutter_test/flutter_test.dart';
import 'package:lotofacil/services/notification_service.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

void main() {
  setUpAll(tz.initializeTimeZones);

  // 2024-09-16 is a Monday.
  tz.TZDateTime at(int day, int hour) =>
      tz.TZDateTime(tz.getLocation('America/Sao_Paulo'), 2024, 9, day, hour);

  test('reminders cover Monday to Saturday', () {
    expect(NotificationService.drawWeekdays, [1, 2, 3, 4, 5, 6]);
  });

  group('nextInstanceOf', () {
    test('later today when the time has not passed', () {
      final next = NotificationService.nextInstanceOf(DateTime.monday, 11, 0, at(16, 9));
      expect(next, at(16, 11));
    });

    test('this week when the weekday is still ahead', () {
      // Monday 12:00 → Wednesday 11:00 of the same week (not 9 days later).
      final next = NotificationService.nextInstanceOf(DateTime.wednesday, 11, 0, at(16, 12));
      expect(next, at(18, 11));
    });

    test('next week when today\'s time already passed', () {
      final next = NotificationService.nextInstanceOf(DateTime.monday, 11, 0, at(16, 12));
      expect(next, at(23, 11));
    });
  });
}
