import 'package:intl/intl.dart';

/// A number with fixed decimals in the given locale: "8,6" in pt/es, "8.6"
/// in en. Pass `Localizations.localeOf(context).toString()`.
String formatDecimal(num value, String locale, {int digits = 1}) =>
    NumberFormat.decimalPatternDigits(locale: locale, decimalDigits: digits).format(value);

/// Formats a BRL amount as "R$ 1.500.000,00" / "R$ 1.500,00" etc.
String formatBrl(double? value, {bool withDecimals = true}) {
  if (value == null) return 'R\$ —';
  final cents = withDecimals ? (value * 100).round() : (value.round() * 100);
  final s = cents.toString().padLeft(3, '0');
  final intPart = s.substring(0, s.length - 2);
  final decPart = s.substring(s.length - 2);
  // Insert thousands separators.
  final buf = StringBuffer();
  for (int i = 0; i < intPart.length; i++) {
    if (i > 0 && (intPart.length - i) % 3 == 0) buf.write('.');
    buf.write(intPart[i]);
  }
  return withDecimals ? 'R\$ $buf,$decPart' : 'R\$ $buf';
}

/// Compact version: 1.5M, 2.3M, 850k, otherwise full BRL.
String formatBrlCompact(double? value) {
  if (value == null) return 'R\$ —';
  if (value >= 1000000) {
    final m = value / 1000000;
    return 'R\$ ${m.toStringAsFixed(m % 1 == 0 ? 0 : 1).replaceAll('.', ',')}M';
  }
  if (value >= 1000) {
    final k = value / 1000;
    return 'R\$ ${k.toStringAsFixed(k % 1 == 0 ? 0 : 1).replaceAll('.', ',')}k';
  }
  return formatBrl(value, withDecimals: false);
}
