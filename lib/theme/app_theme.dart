import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'design_tokens.dart';

class AppTheme {
  static TextTheme _textTheme(Color onSurface) {
    return TextTheme(
      displayLarge: GoogleFonts.spaceGrotesk(
        fontWeight: FontWeight.w800,
        fontSize: 32,
        letterSpacing: -1.12,
        color: onSurface,
        height: 0.92,
      ),
      titleLarge: GoogleFonts.spaceGrotesk(
        fontWeight: FontWeight.w800,
        fontSize: 24,
        letterSpacing: -0.6,
        color: onSurface,
      ),
      titleMedium: GoogleFonts.spaceGrotesk(
        fontWeight: FontWeight.w700,
        fontSize: 18,
        letterSpacing: -0.4,
        color: onSurface,
      ),
      titleSmall: GoogleFonts.spaceGrotesk(
        fontWeight: FontWeight.w700,
        fontSize: 15,
        color: onSurface,
      ),
      bodyLarge: GoogleFonts.spaceGrotesk(fontSize: 15, height: 1.5, color: onSurface),
      bodyMedium: GoogleFonts.spaceGrotesk(fontSize: 14, height: 1.5, color: onSurface),
      bodySmall: GoogleFonts.spaceGrotesk(fontSize: 12, height: 1.5, color: onSurface),
      labelLarge: GoogleFonts.spaceGrotesk(fontSize: 14, fontWeight: FontWeight.w700, color: onSurface),
      labelMedium: GoogleFonts.spaceGrotesk(fontSize: 12, fontWeight: FontWeight.w700, color: onSurface),
      labelSmall: GoogleFonts.spaceMono(fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 1.5, color: onSurface),
    );
  }

  static ThemeData _buildTheme(LotoSurface s, Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      extensions: [s],
      textTheme: _textTheme(s.textPrimary),
      scaffoldBackgroundColor: s.pageBg,
      colorScheme: ColorScheme(
        brightness: brightness,
        // --ink / --cream: the same as the hero in light, but readable on the
        // dark page too (checkboxes, focus, pickers…).
        primary: s.textPrimary,
        onPrimary: s.pageBg,
        secondary: LotoTokens.lime,
        onSecondary: LotoTokens.ink,
        tertiary: LotoTokens.green,
        onTertiary: LotoTokens.cream,
        surface: s.surface,
        onSurface: s.textPrimary,
        surfaceContainerLowest: s.pageBg,
        surfaceContainerLow: s.pageBg,
        surfaceContainer: s.softTint,
        onSurfaceVariant: s.textMuted,
        outline: s.textPrimary,
        outlineVariant: s.hairline,
        error: LotoTokens.error,
        onError: Colors.white,
      ),
      // Spinners/progress bars get the brand accent rather than `primary`.
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: isDark ? LotoTokens.lime : LotoTokens.green,
      ),
      cardTheme: CardThemeData(
        color: s.surface,
        elevation: 0,
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        shape: RoundedRectangleBorder(
          side: BorderSide(color: s.cardBorder, width: 1.5),
          borderRadius: BorderRadius.circular(LotoTokens.rMd),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: s.textPrimary,
          foregroundColor: s.pageBg,
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
          minimumSize: const Size(0, 50),
          shape: const StadiumBorder(),
          textStyle: GoogleFonts.spaceGrotesk(fontWeight: FontWeight.w700, fontSize: 15),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: s.textPrimary,
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
          minimumSize: const Size(0, 48),
          shape: const StadiumBorder(),
          side: BorderSide(width: 1.5, color: s.cardBorder),
          textStyle: GoogleFonts.spaceGrotesk(fontWeight: FontWeight.w700, fontSize: 14),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: s.textPrimary,
          textStyle: GoogleFonts.spaceGrotesk(fontWeight: FontWeight.w700, fontSize: 13),
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: s.pageBg,
        foregroundColor: s.textPrimary,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: GoogleFonts.spaceGrotesk(
          fontWeight: FontWeight.w800,
          fontSize: 17,
          letterSpacing: -0.34,
          color: s.textPrimary,
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: s.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(LotoTokens.rMd),
          side: BorderSide(color: s.cardBorder, width: 1.5),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: s.pageBg,
        modalBackgroundColor: s.pageBg,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        elevation: 0,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: s.textPrimary,
        contentTextStyle: GoogleFonts.spaceGrotesk(
          color: s.pageBg,
          fontWeight: FontWeight.w600,
        ),
        behavior: SnackBarBehavior.floating,
        shape: const StadiumBorder(),
      ),
      iconTheme: IconThemeData(color: s.textPrimary, size: 20),
      dividerTheme: DividerThemeData(
        color: s.hairline,
        thickness: 1,
        space: 1,
      ),
      // Brand "forest" highlight in light; a neutral one on the dark base.
      highlightColor: (isDark ? s.textPrimary : LotoTokens.forest).withValues(alpha: 0.12),
    );
  }

  static ThemeData get lightTheme => _buildTheme(LotoSurface.light, Brightness.light);
  static ThemeData get darkTheme => _buildTheme(LotoSurface.dark, Brightness.dark);
}
