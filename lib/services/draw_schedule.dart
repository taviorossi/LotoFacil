/// Compute upcoming Lotofácil draw datetimes. The Caixa Lotofácil is drawn
/// Mon, Tue, Wed, Thu, Fri, Sat at ~20:00 BRT. If the API provides
/// `dataProximoConcurso`, prefer that and just attach a 20:00 time.
library;

import 'package:intl/intl.dart';

/// Returns the upcoming draw datetime.
///
/// - If [apiNextDate] is supplied (date-only from Caixa), it is used and the
///   time is set to 20:00 local.
/// - Otherwise, find the next weekday Mon–Sat (skipping Sunday) at 20:00.
DateTime nextDrawDateTime({DateTime? apiNextDate, DateTime? now}) {
  final n = now ?? DateTime.now();

  if (apiNextDate != null) {
    // Cap time at 20:00 on that calendar day.
    final scheduled = DateTime(apiNextDate.year, apiNextDate.month, apiNextDate.day, 20, 0);
    if (scheduled.isAfter(n)) return scheduled;
    // Fall through to weekday rollover.
  }

  var candidate = DateTime(n.year, n.month, n.day, 20, 0);
  // If it's already past 20:00 today, start from tomorrow.
  if (!candidate.isAfter(n)) candidate = candidate.add(const Duration(days: 1));

  // Skip Sundays (DateTime.sunday == 7).
  while (candidate.weekday == DateTime.sunday) {
    candidate = candidate.add(const Duration(days: 1));
  }
  return candidate;
}

/// Weekday short label in pt-BR ("seg", "ter", "qua", "qui", "sex", "sáb", "dom").
String weekdayPtShort(DateTime d) {
  switch (d.weekday) {
    case DateTime.monday:
      return 'seg';
    case DateTime.tuesday:
      return 'ter';
    case DateTime.wednesday:
      return 'qua';
    case DateTime.thursday:
      return 'qui';
    case DateTime.friday:
      return 'sex';
    case DateTime.saturday:
      return 'sáb';
    default:
      return 'dom';
  }
}

/// "DD / mês" (pt-BR) for display.
String formatDayMonthPt(DateTime d) {
  const months = [
    'jan', 'fev', 'mar', 'abr', 'mai', 'jun',
    'jul', 'ago', 'set', 'out', 'nov', 'dez',
  ];
  return '${d.day.toString().padLeft(2, '0')} / ${months[d.month - 1]}';
}

/// Short weekday label for [localeTag] (e.g. "ter" in pt, "Tue" in en,
/// "mar" in es). Portuguese keeps the app's own labels; other locales use
/// intl's CLDR data, falling back to pt if it isn't loaded.
String weekdayShort(DateTime d, String localeTag) {
  if (localeTag.startsWith('pt')) return weekdayPtShort(d);
  try {
    return _stripDot(DateFormat.E(localeTag).format(d));
  } catch (_) {
    return weekdayPtShort(d);
  }
}

/// "DD / month" for [localeTag]; identical to [formatDayMonthPt] in pt.
String formatDayMonth(DateTime d, String localeTag) {
  if (localeTag.startsWith('pt')) return formatDayMonthPt(d);
  try {
    final month = _stripDot(DateFormat.MMM(localeTag).format(d)).toLowerCase();
    return '${d.day.toString().padLeft(2, '0')} / $month';
  } catch (_) {
    return formatDayMonthPt(d);
  }
}

String _stripDot(String s) => s.endsWith('.') ? s.substring(0, s.length - 1) : s;
