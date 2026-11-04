# LotoGenius

An Android app, built with Flutter, for generating, organizing and checking games for the Brazilian Lotofácil lottery (pick 15–20 of 25 numbers). The interface is available in Portuguese, English and Spanish.

Every Lotofácil draw is independent and all combinations are equally likely. In a backtest on 400 real draws, every generation strategy performed the same as random picks. The app helps you organize your bets and keep track of them; it does not predict results.

## Features

- **Game generator**: 15–20 numbers per game, generated one at a time or in batches. Filters cover fixed and excluded numbers, low/high numbers and decades. An optional balance check rejects games whose odd/even split, sum, primes, Fibonacci numbers, consecutive runs or repeats from the last draw fall outside what is typical of ~2000 real draws. The generator shows the exact cost and odds for each ticket size.
- **Strategies**: Conservative (hot numbers), Smart (mix of hot and cold), Aggressive (cold numbers) and Coverage (diversity across your saved games). They organize picks; they don't improve the odds.
- **Guaranteed wheels** (desdobramentos): pick 16–20 numbers and a guarantee. The app builds the smallest set of games it can find that guarantees that score when all 15 drawn numbers are among yours, and shows how likely that condition is.
- **Results and prize checking**: results come from CAIXA's public API. You can check saved games against any contest, including the prizes for 16–20-number bets, and compare a game across contests.
- **Statistics**: hot/cold numbers, a frequency heat map, trends and distributions (odd/even, sum, decades) over a selectable range of draws. These are descriptive only.
- **Receipt import**: scan a CAIXA receipt. The QR code gives the contest, and on-device text recognition reads the numbers, which you confirm on editable grids.
- **Spending control**: mark games as played to track what you bet and won each month against an optional monthly limit.
- **Pool (bolão) calculator**: split the cost and prizes of selected games among participants.
- **Export/import**: JSON, CSV, PDF and QR code.
- **Draw reminders**: local notifications for upcoming draws (held Monday–Saturday at about 20:00 BRT).
- Light and dark themes.

## Getting started

Requirements: Flutter SDK (Dart >=3.0.0 <4.0.0) and an Android device or emulator. The app is Android-only; there is no iOS project.

```bash
flutter pub get
flutter run
```

## Development

```bash
flutter analyze                    # static analysis
flutter test                       # run all tests
flutter build apk --release        # release APK
flutter gen-l10n                   # regenerate localizations after editing lib/l10n/*.arb
dart run flutter_launcher_icons    # regenerate launcher icons from assets/icon/
dart run tool/calibrate_balance.dart [count]   # recompute balance thresholds from CAIXA history
```

## Project structure

```
lib/
├── exceptions/   # API and game exceptions
├── l10n/         # ARB files (pt template, en, es) and generated AppLocalizations
├── models/       # Game, LotteryResult, BalanceCriteria, BetOdds, PrizeInfo, Pool, Spending…
├── providers/    # ChangeNotifier state: games, statistics, spending, notifications, theme, locale
├── screens/      # Screens; tabs/ holds the bottom-navigation tabs
├── services/     # Generation, wheels, statistics, CAIXA API + cache, receipt parsing, export…
├── theme/        # Theme and design tokens (light/dark)
├── widgets/      # Shared widgets; design/ holds the design-system components
└── main.dart
tool/             # Scripts that calibrate the balance thresholds from historical draws
test/             # Unit tests for models, providers and services
```

See `CLAUDE.md` for architecture notes.

## License

This project is not published (`publish_to: 'none'`).
