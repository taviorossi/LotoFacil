# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project

LotoGenius — a Flutter (Dart SDK >=3.0.0 <4.0.0) Android app that generates and analyzes games for the Brazilian Lotofácil lottery (pick 15–20 of 25 numbers). The Dart package name is `lotofacil` (imports are `package:lotofacil/...`). User-facing strings and many code comments/exception messages are Portuguese; UI is localized via ARB files (pt/en/es).

## Commands

```bash
flutter pub get                          # install deps
flutter run                              # run on connected device/emulator
flutter analyze                          # static analysis (uses analysis_options.yaml)
flutter test                             # run all tests
flutter test test/services/lotofacil_service_test.dart   # run a single test file
flutter test --name "respects fixedNumbers"              # run tests matching a name
flutter build apk --release              # build release APK
flutter gen-l10n                         # regenerate AppLocalizations from lib/l10n/*.arb
dart run flutter_launcher_icons          # regenerate launcher icons from assets/icon/
dart run tool/calibrate_balance.dart [count]  # recompute BalanceCriteria windows from live Caixa history
python tool/fetch_history.py [N]         # Python alternative: save N contests to tool/history_sample.json…
python tool/analyze_thresholds.py        # …then print p5..p95 windows from that sample
```

Lints in `analysis_options.yaml` extend `flutter_lints` and additionally enforce `prefer_const_constructors`, `prefer_const_literals_to_create_immutables`, and `avoid_print` — use a logger or remove prints before committing.

Prefer the `dart` MCP server tools (`mcp__dart__analyze_files`, `mcp__dart__run_tests`, `mcp__dart__hot_reload`, `mcp__dart__dart_format`, `mcp__dart__pub`) over the shell equivalents when available.

## Architecture

### Layering

`main.dart` initializes `NotificationService` and `HapticService` before `runApp`, creates **one `StatisticsService` shared by `StatisticsProvider` and `GameProvider`'s `LotofacilService`** (so strategies use the loaded draws — don't construct a second one; get quality scores via `GameProvider.qualityAnalyzer`), wires six `ChangeNotifierProvider`s (locale, theme, statistics, games, notifications, spending) under a single `MultiProvider`, then renders `SplashScreen` → `MainNavigationScreen` (bottom-dock shell hosting `tabs/home_tab`, `games_tab`, `statistics_tab`, `more_tab`, plus an offline banner driven by `connectivity_plus`). Switch tabs from anywhere with `MainNavigationScreen.currentTab` / `showTab(context, tab)`. State generally flows **screens → providers → services → models**; a few screens instantiate pure analyzers directly (e.g. `StrategyComparison`).

- **providers/** — `ChangeNotifier`s that own UI state, persist through `shared_preferences`, and delegate to services. `GameProvider` orchestrates generation (`_generateDistinct`: retries until a game differs enough from saved games, scaled by quantity/fixed count; throws `GameGenerationException` with a code the UI localizes), filters, wheels (`WheelGenerator`), prize checking, and saved games; it takes an optional injected `LotofacilService`.
- **services/** — business logic, constructor-injectable for tests (e.g. `LotofacilService({StatisticsService?, Random?, BalanceCriteria?, GameQualityAnalyzer?})`). Pass a seeded `Random` for deterministic tests.
- **models/** — data classes, including `GenerationStrategy` enum and `BalanceCriteria`.
- **exceptions/** — `ApiException` (with `NetworkException` subtype) and `GameException`.
- **theme/** — `app_theme.dart`, `design_tokens.dart` (`LotoTokens`, `LotoSurface`); shared design widgets in `widgets/design/`. Dark mode works through `LotoSurface.of(context)` (`pageBg`, `surface`, `textPrimary`, `textMuted`, `cardBorder`, `softTint`, `surfaceCoral/Ice`), mirroring the design's flipping CSS tokens (tokens.css; dark is "Noite de sorteio": warm graphite base, forest green only for hero blocks (`invertedSurface`) and wins, lime as the "light" of selections). Use the semantic tokens, not ad-hoc colors: `selBg`/`selFg` for selected chips/pills, `cardBorder` (--edge) / `edgeStrong` / `edgeCoral` / `edgeIce` for outlines, `toggleOn`, `track`, `chipMuted`, `ctaEdge` + `litGlow` (dark-only glows), `goldDeep`; filled buttons and snackbars use `textPrimary` + `pageBg`. Never use `LotoTokens.cream/paper/cream2/ink/inkSoft` for page/card backgrounds or text on them, and always pass an explicit color to `LotoTokens.sans/mono` (their default is fixed ink). Text on lime stays `LotoTokens.ink` in both themes. Show snackbars as `LotoSnackBar` (`widgets/design/loto_snack_bar.dart`, slides in from / out to the bottom edge), not `SnackBar`; a snackbar with an action persists until dismissed unless you pass `persist: false`.
- **Receipt import** (`TicketImportScreen` → `TicketScanService` → `TicketParser`) — the CAIXA receipt QR is `APOSTA{json}` (undocumented; inferred from one sample: `pro` "8" = Lotofácil, `ci`/`cf` = contests, `nsb` = ticket serial — never store or show it). It does **not** contain the numbers; they come from on-device OCR (ML Kit) of the printed lines and are always confirmed by the user on editable grids. Keep parsing in `ticket_parser.dart` (pure, unit-tested) and ML Kit calls in the service.
- **Wheels** (`WheelScreen` → `GameProvider.buildWheel` → `WheelGenerator`) — guaranteed covering designs: if all 15 drawn numbers are among the user's 16–20, some game scores the chosen guarantee. Built greedily on complement bitmasks in an isolate; `WheelGenerator.verify` brute-forces every possible draw and the tests run it for all sizes. Always show the condition's real odds next to a guarantee.
- **Spending control** — a game counts as bet only when `Game.playedAt` is set ("Joguei este jogo" on the detail screen; receipt imports set it automatically). `Spending` (model) derives per-month staked/won; `SpendingProvider` only persists the optional monthly limit. Pool (`Pool` + `PoolScreen`) splits cost/prizes of selected games.
- **Bet price and odds** — `BetOdds` (`models/bet_odds.dart`) holds the single bet price (`betPrice`, set by CAIXA — update it when the price changes) and exact cost/odds per ticket size, shown in the generator.
- **Prizes** — games with 16–20 numbers are C(n,15) bets; use `PrizeInfo.totalPrize(result, gameSize, hits)`, and look up the contest a game was checked against with `StatisticsProvider.resultForContest`, not `latestResult`.

### Generation pipeline

`LotofacilService.generateGame(quantity, ...)` is the single entry point (`generateMultipleGames` wraps it). Flow:

1. `_validateGenerationFeasibility` throws early if fixed/excluded numbers, low/high toggles, and decade toggles (`_decade1` 1–9, `_decade2` 10–19, `_decade3` 20–25) can't be satisfied together; the allowed numbers are computed once (`_allowedNumbers`) and passed down.
2. With `smartBalance: true`, a constraint-propagating fast path builds up to 20 candidates and returns the highest `GameQualityAnalyzer` score among the first 5 balanced ones.
3. Otherwise it falls back to up to 500 random attempts (1 when `smartBalance` is false).

"Balanced" (`_isBalanced`) is defined by `BalanceCriteria`: odd/even diff, sum range (`calculateSumRange` = `quantity*11 .. quantity*15`), repeats vs. the latest draw, prime count, Fibonacci count, longest consecutive run (prime/Fibonacci sets live on `BalanceCriteria`). These thresholds are **empirical p5..p95 windows from ~2000 historical draws**, not heuristics — if you change them, re-derive with `tool/fetch_history.py` + `tool/analyze_thresholds.py` (or `tool/calibrate_balance.dart`) and update the doc comment in `balance_criteria.dart` and the expectations in `test/services/lotofacil_service_test.dart`.

Strategies (`GenerationStrategy`, persisted **by index** — append only, never reorder): `conservative` (hot numbers), `balanced` (shown as "Inteligente"), `aggressive` (cold numbers), `coverage` (diversity vs. `previousGames`). They organize picks; none changes the odds. The ML and genetic strategies were removed after a backtest on 400 real draws showed every strategy indistinguishable from pure chance (mean ≈ 9.0 hits of 15) — don't reintroduce "predictive" features or wording (e.g. "IA", "rede neural") without evidence. Labels live in `l10n/strategy_labels.dart`; icon and tile color in `widgets/design/strategy_style.dart` (shared by home and generator).

### Statistics

`StatisticsService` holds the loaded draws and their frequencies (`drawFrequencies` in `lottery_result.dart` is the one place that counts them) plus `TrendAnalyzer` — descriptive only; pattern "predictions" and pair correlations were removed for presenting noise as signal. Until real draws load, frequencies are uniform (no invented data). `StatisticsProvider` exposes it to the UI; `LotofacilService` reads `latestResult` and frequencies from it.

### Data & caching

`LotteryApiService` calls Caixa's public endpoint `https://servicebus2.caixa.gov.br/portaldeloterias/api/lotofacil` (`/{contest}` for a specific draw) with retry + connectivity checks, caching responses via `ApiCacheService`. Saved games are stored compressed under `saved_games_compressed` in `SharedPreferences` (see `CompressionService`); the legacy `saved_games` key is still read for backward compatibility — preserve that fallback when touching persistence. If decompression fails, the unreadable blob is copied to `saved_games_corrupt_backup` before anything is saved, so a later save can't destroy the user's games; keep that behavior. Provider tests seed storage with `SharedPreferences.setMockInitialValues`.

### Localization

Configured by `l10n.yaml`: ARBs in `lib/l10n/`, template `app_pt.arb`, output class `AppLocalizations` with `nullable-getter: false`. The generated `lib/l10n/app_localizations*.dart` files are checked in — edit the ARBs (all three locales) and run `flutter gen-l10n` rather than hand-editing them. An empty `lib/l10n/intl_en.arb` stub (gitignored) and an untracked `lib/generated/` folder can appear locally (Flutter Intl IDE plugin output); nothing imports them, and the stub makes `flutter gen-l10n` fail with "Multiple arb files with the same 'en' locale" — delete it before regenerating. Runtime locale is controlled by `LocaleProvider`. In pt, CLDR's "one" category includes 0, so a plural with only `=1{…}`/`other{…}` renders the singular for zero ("1 JOGO" with no games) — give pt plurals an explicit `=0{…}`.

### Platform

Android-only: `flutter_launcher_icons.ios: false` and there is no `ios/` folder. Assume Android-only when adding platform-specific code unless explicitly extending support.
