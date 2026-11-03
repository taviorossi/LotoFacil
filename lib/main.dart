import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'providers/game_provider.dart';
import 'providers/statistics_provider.dart';
import 'providers/locale_provider.dart';
import 'providers/notification_provider.dart';
import 'providers/spending_provider.dart';
import 'providers/theme_provider.dart';
import 'services/haptic_service.dart';
import 'services/lotofacil_service.dart';
import 'services/notification_service.dart';
import 'services/statistics_service.dart';
import 'theme/app_theme.dart';
import 'screens/splash_screen.dart';
import 'l10n/app_localizations.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await NotificationService().initialize();
  await HapticService.hydrate();

  // One statistics instance shared by the Statistics UI and the generator, so
  // strategies (hot/cold, repeats-from-last-draw) use the loaded data.
  final statistics = StatisticsService();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => LocaleProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => StatisticsProvider(service: statistics)),
        ChangeNotifierProvider(
          create: (_) => GameProvider(
            service: LotofacilService(statisticsService: statistics),
          ),
        ),
        ChangeNotifierProvider(create: (_) => NotificationProvider()..loadSettings()),
        ChangeNotifierProvider(create: (_) => SpendingProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer2<LocaleProvider, ThemeProvider>(
      builder: (context, localeProvider, themeProvider, child) {
        return MaterialApp(
          title: 'LotoGenius',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: themeProvider.mode,
          locale: localeProvider.locale,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: const SplashScreen(),
        );
      },
    );
  }
}
