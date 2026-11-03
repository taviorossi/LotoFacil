// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Lotofácil Pro';

  @override
  String get home => 'Home';

  @override
  String get games => 'Games';

  @override
  String get statistics => 'Statistics';

  @override
  String get more => 'More';

  @override
  String get generateGame => 'GENERATE GAME';

  @override
  String get generateMultiple => 'MULTIPLE';

  @override
  String get generateMultipleGames => 'Generate Multiple Games';

  @override
  String gamesGenerated(int count) {
    return '$count games generated successfully!';
  }

  @override
  String get gameGenerated => 'Game generated successfully!';

  @override
  String get quantity => 'Quantity';

  @override
  String get numbers => 'numbers';

  @override
  String get filters => 'Advanced Filters';

  @override
  String get fixedNumbers => 'Fixed Numbers (Stubborn)';

  @override
  String get fixedNumbersDescription =>
      'These numbers will ALWAYS appear in games.';

  @override
  String get excludedNumbers => 'Excluded Numbers';

  @override
  String get excludedNumbersDescription =>
      'These numbers will NEVER appear in games.';

  @override
  String get clearFilters => 'Clear Filters';

  @override
  String get confirm => 'Confirm';

  @override
  String adjustFilters(int needed) {
    return 'Adjust filters to have at least $needed numbers available';
  }

  @override
  String get strategy => 'Strategy';

  @override
  String get conservative => 'Conservative';

  @override
  String get balanced => 'Balanced';

  @override
  String get aggressive => 'Aggressive';

  @override
  String get coverage => 'Coverage';

  @override
  String generatedGames(int count) {
    return 'Generated Games ($count)';
  }

  @override
  String get noGames => 'No games generated yet';

  @override
  String get checkGames => 'Check games';

  @override
  String get clearChecks => 'Clear checks';

  @override
  String checkWithContest(int number) {
    return 'Games checked with contest $number';
  }

  @override
  String get updateStatistics => 'Update statistics to get the latest result';

  @override
  String get selectContest => 'Select Contest';

  @override
  String contest(int number) {
    return 'Contest $number';
  }

  @override
  String get noContestsAvailable => 'No contests available';

  @override
  String get couldNotLoadContests => 'Could not load contests';

  @override
  String get detailedStatistics => 'Detailed statistics';

  @override
  String get understood => 'Got it';

  @override
  String get exportImport => 'Export/Import';

  @override
  String get export => 'Export';

  @override
  String get import => 'Import';

  @override
  String get exportSuccess => 'Games exported successfully!';

  @override
  String get importSuccess => 'Games imported successfully!';

  @override
  String get exportError => 'Error exporting games';

  @override
  String get importError => 'Error importing games';

  @override
  String get settings => 'Settings';

  @override
  String get appearance => 'Appearance';

  @override
  String get lightMode => 'Light Mode';

  @override
  String get darkMode => 'Dark Mode';

  @override
  String get systemMode => 'Follow System';

  @override
  String get language => 'Language';

  @override
  String get portuguese => 'Portuguese';

  @override
  String get english => 'English';

  @override
  String get spanish => 'Spanish';

  @override
  String get wheelGenerator => 'Generate Wheel System';

  @override
  String get abbreviatedWheel => 'Abbreviated Wheel';

  @override
  String get fullWheel => 'Full Wheel';

  @override
  String get maxGames => 'Max Games';

  @override
  String get selectNumbers => 'Select numbers for the wheel';

  @override
  String get attention => 'Attention!';

  @override
  String fullWheelWillGenerate(int count) {
    return 'Full wheel will generate $count games.';
  }

  @override
  String get considerAbbreviated =>
      'This might be too much! Consider using abbreviated wheel.';

  @override
  String wheelGeneratedSuccess(String type) {
    return '$type wheel generated successfully!';
  }

  @override
  String get abbreviated => 'abbreviated';

  @override
  String get full => 'full';

  @override
  String get aboutPatterns => 'About Patterns';

  @override
  String get patternsDescription =>
      'This analysis identifies frequent patterns in historical Lotofácil results, such as sequences, clusters, and number pairs that appear together frequently. Use this information to create more strategic games.';

  @override
  String get close => 'Close';

  @override
  String get information => 'Information';

  @override
  String get error => 'Error';

  @override
  String get tryAgain => 'Try Again';

  @override
  String get noConnection => 'No internet connection';

  @override
  String get connectionTimeout => 'Connection timeout';

  @override
  String get errorLoadingData => 'Error loading data';

  @override
  String get anErrorOccurred => 'An error occurred';

  @override
  String get duplicateGame => 'Duplicate game. Try again.';

  @override
  String get similarGame => 'Game too similar. Try again.';

  @override
  String get insufficientNumbers => 'Insufficient numbers available';

  @override
  String get selectMoreNumbers => 'Select more numbers';

  @override
  String get quantityBetween => 'Quantity must be between 15 and 20';

  @override
  String get fullWheelTooMany =>
      'Full wheel would generate too many games. Use abbreviated wheel or select fewer numbers.';

  @override
  String get fixedExcludedSame =>
      'Fixed and excluded numbers cannot be the same';

  @override
  String get fixedExceedsQuantity =>
      'Number of fixed numbers exceeds game size';

  @override
  String get noNumbersAvailable => 'No numbers available for selection';

  @override
  String get errorImportingJSON => 'Error importing JSON file';

  @override
  String get errorImportingCSV => 'Error importing CSV file';

  @override
  String get needHistoricalResults =>
      'Historical results are needed for simulation';

  @override
  String get availableNumbers => 'Available Numbers';

  @override
  String get insufficientNumbersWarning => 'Warning: Insufficient Numbers';

  @override
  String get available => 'Available';

  @override
  String get needed => 'Needed';

  @override
  String attentionFilters(int available, int needed) {
    return 'Attention: With these filters, only $available numbers will be available, but you need $needed. Enable other filters or reduce the game quantity.';
  }

  @override
  String get quantityOfNumbers => 'Number Quantity';

  @override
  String get generationStrategy => 'Generation Strategy';

  @override
  String get chooseStrategy => 'Choose how numbers will be selected';

  @override
  String get recentGames => 'Recent Games';

  @override
  String get totalGames => 'Total Games';

  @override
  String get wins => 'Wins';

  @override
  String get bestScore => 'Best Score';

  @override
  String get myGames => 'My Games';

  @override
  String get emptyStateNoGamesSubtitle =>
      'Use the buttons above to generate your games';

  @override
  String get emptyStateNoSearchResults => 'No games found';

  @override
  String get emptyStateNoSearchResultsSubtitle =>
      'Try adjusting filters or search';

  @override
  String get emptyStateClearFilters => 'Clear Filters';

  @override
  String get emptyStateNoData => 'No data available';

  @override
  String get emptyStateNoDataSubtitle => 'Refresh to load the latest data';

  @override
  String get notifications => 'Notifications';

  @override
  String get notificationsDescription => 'Enable all notifications';

  @override
  String get contestReminders => 'Contest Reminders';

  @override
  String get contestRemindersDescription => 'Notify before draws';

  @override
  String get reminderTime => 'Reminder Time';

  @override
  String get newResults => 'New Results';

  @override
  String get newResultsDescription => 'Notify when there are new results';

  @override
  String get prizeNotifications => 'Prize Notifications';

  @override
  String get prizeNotificationsDescription => 'Notify when your games win';

  @override
  String get contestReminderTitle => 'Draw Reminder';

  @override
  String get contestReminderBody =>
      'Lotofácil draw today! Don\'t forget to play.';

  @override
  String newResultTitle(int number) {
    return 'New Result - Contest $number';
  }

  @override
  String get newResultBody => 'Check the drawn numbers';

  @override
  String get prizeTitle => 'Congrats! You won!';

  @override
  String prizeBodySingle(int matches, int contest) {
    return 'One of your games had $matches hits in contest $contest!';
  }

  @override
  String prizeBodyMultiple(int count, int contest, int best) {
    return '$count of your games had hits in contest $contest! Best: $best hits.';
  }

  @override
  String get theme => 'Theme';

  @override
  String get selectTheme => 'Select Theme';

  @override
  String get hapticFeedback => 'Haptic Feedback';

  @override
  String get hapticFeedbackDescription => 'Vibration when touching elements';

  @override
  String get about => 'About';

  @override
  String get appDescription => 'Statistics-based game generator';

  @override
  String get version => 'Version';

  @override
  String get loading => 'Loading...';

  @override
  String get actions => 'Actions';

  @override
  String get settingsAndPreferences => 'Settings and preferences';

  @override
  String get shareAndImportGames => 'Share and import games';

  @override
  String get chooseContestToCheck => 'Choose contest to check games';

  @override
  String get strategyComparison => 'Strategy Comparison';

  @override
  String get strategyComparisonDescription =>
      'Performance analysis by strategy';

  @override
  String get correlationAnalysisDescription => 'Correlations between numbers';

  @override
  String get patternPredictions => 'Pattern Predictions';

  @override
  String get patternPredictionsDescription =>
      'Predicted patterns for next draws';

  @override
  String get hot => 'Hot';

  @override
  String get cold => 'Cold';

  @override
  String get numberThermometer => 'Number Thermometer';

  @override
  String get intelligenceXRay => 'Intelligence X-Ray';

  @override
  String get trainingModel => 'TRAINING MODEL...';

  @override
  String get modelUpdated => 'MODEL UPDATED';

  @override
  String get contestLabel => 'Contest:';

  @override
  String get confidence => 'CONFIDENCE';

  @override
  String get numberLabel => 'Number';

  @override
  String get probability => 'Prob:';

  @override
  String get processing => 'PROCESSING...';

  @override
  String get replayLearning => 'REPLAY LEARNING';

  @override
  String get sortBy => 'Sort by:';

  @override
  String get date => 'Date';

  @override
  String get points => 'Points';

  @override
  String get numbersLabel => 'Numbers';

  @override
  String get showCoverageAnalysis => 'Show coverage analysis';

  @override
  String get searchByNumbers => 'Search by numbers...';

  @override
  String get share => 'Share';

  @override
  String get clear => 'Clear';

  @override
  String get lastResult => 'Last result';

  @override
  String get selectContestLabel => 'Select contest';

  @override
  String get gamesLabel => 'game';

  @override
  String get gamesLabelPlural => 'games';

  @override
  String get csvHeader => 'Game,Numbers,Creation Date,Points,Contest';

  @override
  String get pdfTitle => 'My Lotofácil Games';

  @override
  String get pdfTotalGames => 'Total games:';

  @override
  String get pdfGeneratedBy => 'Generated by LotoGenius';

  @override
  String get pdfNumbers => 'Numbers';

  @override
  String get pdfContest => 'Contest';

  @override
  String get appSubtitle => 'Smart Game Generator';

  @override
  String get loadingLocalData => 'Loading local data...';

  @override
  String get loadingStatistics => 'Loading statistics...';

  @override
  String get finalizing => 'Finalizing...';

  @override
  String get loadingError => 'Error loading. Continuing...';

  @override
  String get toggleTheme => 'Toggle theme';

  @override
  String get updateStatisticsAPI => 'Update statistics from API';

  @override
  String filtersAdvancedFormat(int fixed, int excluded) {
    return 'Advanced Filters ($fixed Fixed, $excluded Excluded)';
  }

  @override
  String gameCount(int count) {
    return '$count games';
  }

  @override
  String get shareGamesTitle => 'My Lotofácil Games:\n\n';

  @override
  String get moreHello => 'Hello!';

  @override
  String get moreStartFirstGame => 'START BY GENERATING YOUR FIRST GAME';

  @override
  String moreStatsLine(int games, int wins) {
    return '$games GAMES · $wins WINS';
  }

  @override
  String get morePillWins => 'Wins';

  @override
  String get morePillGames => 'Games';

  @override
  String get morePillBest => 'Best';

  @override
  String get morePreferences => 'Preferences';

  @override
  String get moreVibration => 'Vibration';

  @override
  String get moreGameSection => 'Game';

  @override
  String get moreDefaultStrategy => 'Default strategy';

  @override
  String get moreDefaultFilters => 'Default filters';

  @override
  String moreActiveCount(int count) {
    return '$count active';
  }

  @override
  String get moreSmartBalance => 'Automatic balance';

  @override
  String get moreAnalysisSection => 'Analytics';

  @override
  String get moreDataSection => 'Data';

  @override
  String get moreExportImport => 'Export / Import games';

  @override
  String get moreSelectContest => 'Select contest';

  @override
  String get moreAboutApp => 'About the app';

  @override
  String get moreRateApp => 'Rate the app';

  @override
  String get aboutVersion => 'Version';

  @override
  String get aboutDisclaimerTitle => 'Disclaimer';

  @override
  String get aboutDisclaimerBody =>
      'LotoGenius is an independent app and is not affiliated with Caixa Econômica Federal or Lotofácil. Generated games are for entertainment and statistical analysis only — no prizes are guaranteed. Play responsibly.';

  @override
  String get aboutPrivacyPolicy => 'Privacy Policy';

  @override
  String get aboutOpenSourceLicenses => 'Open-source licenses';

  @override
  String get shareAppMessage =>
      'Check out LotoGenius — a smart Lotofácil game generator!';

  @override
  String get general => 'General';

  @override
  String get strategyEyebrow => 'DEFAULT STRATEGY';

  @override
  String get filtersEyebrow => 'DEFAULT FILTERS';

  @override
  String get languageEyebrow => 'LANGUAGE';

  @override
  String moreFiltersSummary(int fixed, int excluded) {
    return 'Fixed: $fixed · Excluded: $excluded';
  }

  @override
  String get moreConfigureIndividualNumbers =>
      'Configure individual numbers in the Generate screen.';

  @override
  String get filterExcludeLow => 'Exclude low numbers (1–12)';

  @override
  String get filterExcludeHigh => 'Exclude high numbers (13–25)';

  @override
  String get filterExcludeDecade1 => 'Exclude 1st group (1–9)';

  @override
  String get filterExcludeDecade2 => 'Exclude 2nd group (10–19)';

  @override
  String get filterExcludeDecade3 => 'Exclude 3rd group (20–25)';

  @override
  String filterMaxGap(int gap) {
    return 'Max gap: $gap';
  }

  @override
  String get clearAllFilters => 'Clear all filters';

  @override
  String get exportImportTitle => 'Export/Import Games';

  @override
  String get strategyComparisonTitle => 'Strategy Comparison';

  @override
  String get cancel => 'Cancel';

  @override
  String get noDataAvailable => 'No data available';

  @override
  String get strategyNoData => 'No data available';

  @override
  String get strategyNoDataSubtitle =>
      'Generate games with different strategies\nto see comparisons';

  @override
  String get strategyRanking => 'Strategy Ranking';

  @override
  String get strategyTotalGames => 'Total Games';

  @override
  String get strategyChecked => 'Checked';

  @override
  String get strategyWinRate => 'Win Rate';

  @override
  String get strategyAvgPoints => 'Avg. Points';

  @override
  String get strategyPointDistribution => 'Points Distribution';

  @override
  String get exportGames => 'Export Games';

  @override
  String get exportNoGames => 'No games to export';

  @override
  String get exportAsJson => 'Export as JSON';

  @override
  String get exportAsCsv => 'Export as CSV';

  @override
  String get exportAsPdf => 'Export as PDF';

  @override
  String get shareAsText => 'Share as Text';

  @override
  String get qrCodes => 'QR Codes';

  @override
  String get qrCodesDescription => 'View or share QR codes of your games';

  @override
  String get viewQrCodes => 'View QR Codes';

  @override
  String get importGames => 'Import Games';

  @override
  String get importDescription => 'Import games from a JSON or CSV file';

  @override
  String get selectFile => 'Select File';

  @override
  String get csvExportedSuccess => 'Games exported as CSV!';

  @override
  String get pdfExportedSuccess => 'PDF exported successfully!';

  @override
  String exportErrorPrefix(String error) {
    return 'Export error: $error';
  }

  @override
  String exportPdfErrorPrefix(String error) {
    return 'PDF export error: $error';
  }

  @override
  String shareErrorPrefix(String error) {
    return 'Share error: $error';
  }

  @override
  String importErrorPrefix(String error) {
    return 'Import error: $error';
  }

  @override
  String get qrCodesScreenTitle => 'Games\' QR Codes';

  @override
  String gameNumberLabel(int index) {
    return 'Game $index';
  }

  @override
  String get viewFullscreen => 'View fullscreen';

  @override
  String get noValidGamesInFile => 'No valid games found in the file';

  @override
  String get confirmImport => 'Confirm Import';

  @override
  String importHowMany(int count) {
    return 'Import $count games?';
  }

  @override
  String get genFiltersTooRestrictive =>
      'Filters too restrictive: game generated without meeting all balance criteria.';

  @override
  String get genFixedTitle => 'FIXED · Always drawn';

  @override
  String get genFixedSubtitle => 'Tap to include';

  @override
  String get genExcludedTitle => 'EXCLUDED · Never drawn';

  @override
  String genExcludedSubtitleMax(int max) {
    return 'Max $max';
  }

  @override
  String get genSpin => 'Spin!';

  @override
  String get revealCalculating => 'Calculating…';

  @override
  String revealNumbersCount(int count) {
    return '$count numbers';
  }

  @override
  String revealQuality(int score) {
    return 'BALANCE $score/100';
  }

  @override
  String revealEvens(int count) {
    return 'Evens: $count';
  }

  @override
  String revealOdds(int count) {
    return 'Odds: $count';
  }

  @override
  String revealSum(int sum) {
    return 'Sum: $sum';
  }

  @override
  String get revealAgain => 'Again';

  @override
  String get revealViewGames => 'View games';

  @override
  String get intelligent => 'Smart';

  @override
  String get gameDetailNotPrized => 'Not a winner\nthis time';

  @override
  String get compare => 'Compare';

  @override
  String get delete => 'Delete';

  @override
  String get previousDraws => 'Previous draws';

  @override
  String get gamesUnchecked => 'UNCHECKED';

  @override
  String get statsAnalysisEyebrow => 'ANALYSIS';

  @override
  String get statsTabTitle => 'Statistics';

  @override
  String get statsAll25 => 'All 25 numbers';

  @override
  String get statsTop3 => 'Top 3 numbers';

  @override
  String get statsHottest => 'HOTTEST NUMBER';

  @override
  String get deleteGameTitle => 'Delete game?';

  @override
  String get deleteGameMessage =>
      'This action cannot be undone after you leave this screen.';

  @override
  String get deleteGameUndoLabel => 'Undo';

  @override
  String get deleteGameRemoved => 'Game removed';

  @override
  String get shareGamesHeader => 'My Lotofácil games:';

  @override
  String get shareGameLinePrefix => 'Game:';

  @override
  String genPartialBatch(int count, int requested) {
    return 'Only $count of $requested distinct games could be generated with these filters.';
  }

  @override
  String get genErrorTooSimilar =>
      'Couldn\'t generate a game different enough from your saved ones. Adjust the filters or delete old games.';

  @override
  String get genErrorFilters =>
      'The selected filters don\'t allow a valid game. Review fixed, excluded and range filters.';

  @override
  String genQuantityBelowFixed(int count, int quantity) {
    return 'You have $count fixed numbers. Remove some to play with $quantity.';
  }

  @override
  String genFixedLimit(int max) {
    return 'Fixed limit reached: at most $max for this game.';
  }

  @override
  String genExcludedLimit(int max) {
    return 'You can exclude at most $max numbers for this game.';
  }

  @override
  String get revealSpinning => '· · · SPINNING · · ·';

  @override
  String get revealYourGame => 'YOUR LUCKY GAME';

  @override
  String revealGameOf(int index, int total) {
    return 'GAME $index OF $total';
  }

  @override
  String get importNothingNew => 'All games in the file are already saved.';

  @override
  String importSkippedDuplicates(int added, int skipped) {
    return '$added games imported · $skipped already existed.';
  }

  @override
  String get qrCodeHint =>
      'Show or share this QR code: it contains the game\'s numbers.';

  @override
  String get notificationsPermissionDenied =>
      'Notifications are blocked. Allow them in Android settings to turn this on.';

  @override
  String get retry => 'Try again';

  @override
  String get statsInfoTitle => 'Reading the analysis';

  @override
  String get statsInfoBody =>
      'Numbers are computed from the most recent draws chosen in the selector.\n\n• Hot: numbers drawn most often in the period.\n• Cold: numbers drawn least often.\n• Heat map: how often each number came up, from blue (less) to red (more).\n• Trend: compares frequency across periods.\n\nStatistics describe the past. Every draw is independent and all combinations are equally likely.';

  @override
  String get genInfoTitle => 'How the generator works';

  @override
  String get genInfoBody =>
      '• Quantity: playing more numbers (up to 20) raises your chances and also the ticket price.\n• Strategy: how numbers are picked — Smart (mix), Conservative (most drawn), Aggressive (least drawn) or Coverage (spreads across your games).\n• Fixed numbers always go in; excluded numbers never do.\n• Smart balance (in More) keeps the sum, odd/even split and repeats within the range of real draws.\n\nNo strategy raises the real odds of winning: every draw is independent. They only organize your picks.';

  @override
  String get gamesDeleteAll => 'Delete all games';

  @override
  String get gamesDeleteAllTitle => 'Delete all games?';

  @override
  String gamesDeleteAllMessage(int count) {
    return '$count games will be removed. This can\'t be undone.';
  }

  @override
  String get statsLoading => 'Loading draws…';

  @override
  String get statsNoData => 'Couldn\'t load the draws. Check your connection.';

  @override
  String get gamesResultUnavailable =>
      'Latest result unavailable for checking.';

  @override
  String get navHome => 'HOME';

  @override
  String get navGames => 'GAMES';

  @override
  String get navAnalysis => 'ANALYSIS';

  @override
  String get navMore => 'MORE';

  @override
  String get strategyConservativeDesc => 'Favors the most drawn numbers (hot)';

  @override
  String get strategyBalancedDesc => 'Mixes hot and cold numbers';

  @override
  String get strategyAggressiveDesc =>
      'Focuses on the least drawn numbers (cold)';

  @override
  String get strategyCoverageDesc => 'Maximizes diversity across games';

  @override
  String homeLastResultEyebrow(int number, String date) {
    return 'CONTEST $number · $date';
  }

  @override
  String get homeSeeMore => 'See more';

  @override
  String get homeHotColdEyebrow => 'ANALYSIS · LAST 25 DRAWS';

  @override
  String get homeHotColdTitle => 'Hot & cold';

  @override
  String homeYourGamesEyebrow(int count) {
    return '$count GAMES · SWIPE';
  }

  @override
  String get homeYourGamesTitle => 'Your games';

  @override
  String get homeSeeAll => 'See all';

  @override
  String get homeStrategiesEyebrow => 'STRATEGIES';

  @override
  String get homeStrategiesTitle => 'Patterns';

  @override
  String homeNextDrawEyebrow(String weekday, String date) {
    return 'NEXT DRAW · $weekday $date';
  }

  @override
  String get homeContestTitle => 'Contest';

  @override
  String homeContestNumber(int number) {
    return 'no. $number';
  }

  @override
  String get homeEstimate => 'ESTIMATE';

  @override
  String get homeCountdownIn => 'IN';

  @override
  String get homeStatGames => 'GAMES';

  @override
  String get homeStatHits => 'WINS';

  @override
  String get homeStatBest => 'BEST';

  @override
  String get homeCtaEyebrow => 'SLOT MACHINE';

  @override
  String get homeCtaLine1 => 'New';

  @override
  String get homeCtaLine2 => 'game';

  @override
  String get home15Hits => '15 MATCHES';

  @override
  String get homePrize15 => '15 PTS PRIZE';

  @override
  String get homeWinnersUnknown => '— winners';

  @override
  String get homeAccumulated => 'Rolled over';

  @override
  String homeWinners(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count winners',
      one: '1 winner',
    );
    return '$_temp0';
  }

  @override
  String get hotEyebrow => 'HOT';

  @override
  String get coldEyebrow => 'COLD';

  @override
  String gameNumberEyebrow(String number) {
    return 'GAME #$number';
  }

  @override
  String pointsUpper(int count) {
    return '$count PTS';
  }

  @override
  String pointsLower(int count) {
    return '$count pts';
  }

  @override
  String get homeTileBalancedSub => 'Balances odd/even + sum';

  @override
  String get homeTileConservativeSub => 'Most drawn numbers';

  @override
  String get homeTileCoverageSub => 'Maximum diversity';

  @override
  String get gamesFilterAll => 'All';

  @override
  String get gamesFilterUnchecked => 'Unchecked';

  @override
  String get gamesFilterChecked => 'Checked';

  @override
  String get gamesTabTitle => 'My games';

  @override
  String gamesCheckedCount(int count) {
    return '$count games checked';
  }

  @override
  String get gamesCheckAll => 'Check all';

  @override
  String get gamesCheck => 'Check';

  @override
  String gamesRowEyebrow(String number, String strategy) {
    return 'GAME #$number · $strategy';
  }

  @override
  String gamesEstimatedPrize(String amount) {
    return 'Estimated prize · $amount';
  }

  @override
  String get gamesEmptyTitle => 'No games yet';

  @override
  String get gamesEmptySubtitle => 'Tap Generate to get started';

  @override
  String get statsPeriodAll => 'All';

  @override
  String statsPeriodCaption(int count, int last) {
    return 'Last $count contests · up to #$last';
  }

  @override
  String get statsNoDataLoaded => 'No data loaded';

  @override
  String get statsViewHeatmap => 'Heatmap';

  @override
  String get statsViewTrend => 'Trend';

  @override
  String get statsViewFrequency => 'Frequency';

  @override
  String get statsExtremesEyebrow => 'EXTREMES';

  @override
  String get statsTop5 => 'Top 5';

  @override
  String get statsTrendStable => 'stable';

  @override
  String get statsHeroPrefix => 'Drawn ';

  @override
  String statsHeroCount(int count, String total) {
    return '$count of $total';
  }

  @override
  String get statsHeroSuffix => ' times';

  @override
  String get statsFrequencyEyebrow => 'FREQUENCY';

  @override
  String get statsEvolutionEyebrow => 'EVOLUTION';

  @override
  String get statsRankingEyebrow => 'RANKING';

  @override
  String get genEyebrow => 'GENERATOR';

  @override
  String get genTitle => 'New game';

  @override
  String get genHowManyNumbers => 'HOW MANY NUMBERS';

  @override
  String get genStrategyEyebrow => 'STRATEGY';

  @override
  String genSpinEyebrow(int count, String strategy) {
    return '$count NUMBERS · $strategy';
  }

  @override
  String get genFiltersEyebrow => 'FILTERS';

  @override
  String genFiltersSummary(int fixed, int excluded) {
    return '$fixed fixed · $excluded excluded';
  }

  @override
  String get detailTicketEyebrow => 'LOTOFÁCIL · TICKET';

  @override
  String get detailOdds => 'ODD';

  @override
  String get detailEvens => 'EVEN';

  @override
  String get detailSum => 'SUM';

  @override
  String detailContestEyebrow(int number) {
    return 'CONTEST $number';
  }

  @override
  String detailPoints(int count) {
    return '$count points';
  }

  @override
  String get detailYouWon => 'YOU WON';

  @override
  String get detailQualityEyebrow => 'GAME BALANCE';

  @override
  String get detailOddEvenDistribution => 'Odd/even distribution';

  @override
  String get detailSumInRange => 'Sum in the ideal range';

  @override
  String get detailStatisticalAlignment => 'Statistical alignment';

  @override
  String get detailPatternConformity => 'Pattern conformity';

  @override
  String get detailBalancedAll => 'Balanced across all criteria.';

  @override
  String detailWeakest(String criterion) {
    return 'Weakest point: $criterion.';
  }

  @override
  String get qualityExcellent => 'Excellent';

  @override
  String get qualityVeryGood => 'Very Good';

  @override
  String get qualityGood => 'Good';

  @override
  String get qualityFair => 'Fair';

  @override
  String get qualityLow => 'Low';

  @override
  String cmpHeaderEyebrow(String number) {
    return 'COMPARISON · GAME #$number';
  }

  @override
  String get cmpYourNumbers => 'YOUR NUMBERS';

  @override
  String get cmpNoDraws => 'No draws loaded';

  @override
  String get cmpCheckConnection => 'Check your connection and try again.';

  @override
  String get cmpDrawsEyebrow => 'DRAWS';

  @override
  String get cmpSortMostPoints => 'Most points';

  @override
  String get cmpSortRecent => 'Recent';

  @override
  String get cmpHistoricalPerformance => 'HISTORICAL PERFORMANCE';

  @override
  String get cmpAverage => 'AVERAGE';

  @override
  String get cmpWorst => 'WORST';

  @override
  String cmpBestContest(int number, int points) {
    return 'Best: contest #$number ($points points)';
  }

  @override
  String get cmpPrizeTiers => 'PRIZE TIERS';

  @override
  String get cmpWinningContests => 'WINNING CONTESTS';

  @override
  String cmpCountOf(int count, int total) {
    return '$count of $total';
  }

  @override
  String get cmpTotalPrize => 'TOTAL PRIZE';

  @override
  String get cmpPtsUnit => 'pts';

  @override
  String get cmpNoPrize => 'No prize';

  @override
  String get splashTagline => 'YOUR LUCK, CALCULATED';

  @override
  String get corrCorrelationLower => 'correlation';

  @override
  String scWinsPercent(String rate) {
    return '$rate% wins';
  }

  @override
  String ptsValue(String value) {
    return '$value pts';
  }

  @override
  String scWinningGamesCount(int count) {
    return '$count winning games (11+ points)';
  }

  @override
  String get scCheckedGames => 'Checked Games';

  @override
  String get scWinningGames => 'Winning Games';

  @override
  String scPointsDistEntry(int points, int count) {
    return '$points pts: ${count}x';
  }

  @override
  String exportAvailableCount(int count) {
    return '$count games available for export';
  }

  @override
  String get exportShareText => 'My Lotofácil games';

  @override
  String get qrShareText => 'QR code of my Lotofácil game';

  @override
  String qrShareError(String error) {
    return 'Error sharing QR code: $error';
  }

  @override
  String get qrDialogTitle => 'Game QR Code';

  @override
  String qrGameWithNumbers(int count) {
    return 'Game with $count numbers';
  }

  @override
  String gamesCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count GAMES',
      one: '1 GAME',
    );
    return '$_temp0';
  }

  @override
  String get gamesSortDate => 'Date';

  @override
  String get gamesSortPoints => 'Points';

  @override
  String get statsPatternsEyebrow => 'OBSERVED PATTERNS';

  @override
  String get statsDistributionTitle => 'Distribution';

  @override
  String get statsOddEvenTitle => 'Odd vs even';

  @override
  String get statsOdds => 'Odd';

  @override
  String get statsEvens => 'Even';

  @override
  String get statsPerDrawAverage => 'Average per draw';

  @override
  String get statsSumTitle => 'Sum of the 15 numbers';

  @override
  String get statsMin => 'Min';

  @override
  String get statsAverage => 'Average';

  @override
  String get statsMax => 'Max';

  @override
  String statsIdealRange(int min, int max) {
    return 'Ideal range: $min–$max';
  }

  @override
  String get statsDecadesTitle => 'Decades';

  @override
  String get statsPerRangeAverage => 'Average numbers per range';

  @override
  String get detailQrCode => 'QR Code';

  @override
  String get homeSeeEverything => 'See all';

  @override
  String get moreSyncResults => 'Sync results';

  @override
  String moreSyncDone(int contest) {
    return 'Results updated up to contest $contest.';
  }

  @override
  String get moreDeleteAll => 'Delete everything';

  @override
  String get moreScanTicket => 'Scan lottery receipt';

  @override
  String get ticketEyebrow => 'LOTTERY STORE';

  @override
  String get ticketTitle => 'Scan receipt';

  @override
  String get ticketIntroTitle => 'Import your store-bought game';

  @override
  String get ticketIntroBody =>
      'Take a photo of the whole receipt, well lit and unfolded. The app reads the QR code and the printed numbers on your device — nothing is sent online. Then just review and save.';

  @override
  String get ticketTakePhoto => 'Take photo';

  @override
  String get ticketFromGallery => 'Choose from gallery';

  @override
  String get ticketReading => 'Reading receipt…';

  @override
  String get ticketNotLotofacil => 'This receipt is not for Lotofácil.';

  @override
  String get ticketReadAnother => 'Scan another receipt';

  @override
  String get ticketNoQr => 'QR CODE NOT READ · CONTEST UNKNOWN';

  @override
  String ticketContest(int contest) {
    return 'CONTEST $contest';
  }

  @override
  String ticketContestRange(int first, int last) {
    return 'CONTESTS $first–$last';
  }

  @override
  String get ticketReviewHint =>
      'Check the numbers against the receipt before saving. Tap a number to fix it.';

  @override
  String get ticketNoNumbers =>
      'Couldn\'t read the numbers. Mark them on the grid below or try another photo.';

  @override
  String ticketGameLabel(String label) {
    return 'GAME $label';
  }

  @override
  String get ticketAddGame => 'Add game';

  @override
  String get ticketInvalidCount => 'Each game needs 15 to 20 numbers.';

  @override
  String ticketSave(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Save $count games',
      one: 'Save game',
    );
    return '$_temp0';
  }

  @override
  String ticketSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count games imported',
      one: '1 game imported',
    );
    return '$_temp0';
  }

  @override
  String ticketSavedChecked(int count, int contest) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count games imported',
      one: '1 game imported',
    );
    return '$_temp0 and checked against contest $contest';
  }

  @override
  String get ticketNothingNew => 'These games are already saved.';

  @override
  String get strategyOther => 'Other';

  @override
  String get homeTileAggressiveSub => 'Least drawn numbers';

  @override
  String balanceBadge(int score) {
    return 'BAL$score';
  }

  @override
  String get detailBalanceNote =>
      'Measures how much the game resembles real draws (sum, odd/even, spread). It doesn\'t change your odds: every combination is equally likely.';

  @override
  String genCost(String price, int bets) {
    String _temp0 = intl.Intl.pluralLogic(
      bets,
      locale: localeName,
      other: '$bets bets',
      one: '1 bet',
    );
    return '$price · $_temp0';
  }

  @override
  String genOdds(String anyPrize, String fifteen) {
    return 'Any prize: 1 in $anyPrize\n15 points: 1 in $fifteen';
  }

  @override
  String get wheelEyebrow => 'WHEEL';

  @override
  String get wheelTitle => 'Guaranteed points';

  @override
  String get wheelEntryTitle => 'Guaranteed wheel';

  @override
  String get wheelEntrySubtitle =>
      'Pick 16 to 20 numbers and guarantee points if they are drawn';

  @override
  String get wheelPickNumbers => 'YOUR NUMBERS';

  @override
  String get wheelPickHint =>
      'Pick 16 to 20 numbers to see the possible guarantees.';

  @override
  String get wheelGuaranteeEyebrow => 'GUARANTEE';

  @override
  String wheelPoints(int points) {
    return '$points points';
  }

  @override
  String wheelGames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count games',
      one: '1 game',
    );
    return '$_temp0';
  }

  @override
  String wheelCondition(int numbers, int points) {
    return 'If all 15 drawn numbers are among your $numbers, at least one game scores $points points.';
  }

  @override
  String wheelConditionOdds(String oneIn) {
    return 'Chance of that in a draw: 1 in $oneIn. Outside that condition there\'s no guarantee — each game has the usual odds.';
  }

  @override
  String wheelTooBig(int max) {
    return 'Too large to save (at most $max games). Pick fewer numbers or a lower guarantee.';
  }

  @override
  String get wheelInfoBody =>
      'A wheel spreads your numbers over several 15-number games so that, if all 15 drawn numbers are among the ones you picked, at least one game reaches the guaranteed score.\n\nThe guarantee is mathematical and checked against every possible draw — but it only applies in that condition, which is rare (the app shows the odds). It doesn\'t raise each game\'s chances; it trades cost for organized coverage of your numbers.';

  @override
  String get poolMenuEntry => 'Set up a pool';

  @override
  String get poolEyebrow => 'POOL';

  @override
  String get poolTitle => 'Split games';

  @override
  String get poolParticipants => 'PARTICIPANTS';

  @override
  String get poolPerPerson => 'EACH PERSON PAYS';

  @override
  String poolTotalLine(int count, String total) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count games',
      one: '1 game',
    );
    return '$_temp0 · total $total';
  }

  @override
  String poolPrizeLine(String total, String perPerson) {
    return 'Prizes won: $total · $perPerson each';
  }

  @override
  String get poolGamesEyebrow => 'POOL GAMES';

  @override
  String get poolSelectAll => 'Select all';

  @override
  String get poolSelectNone => 'Clear selection';

  @override
  String get poolNoGames => 'Generate or import games to set up a pool.';

  @override
  String get poolShare => 'Share with the group';

  @override
  String poolShareHeader(int count, int people) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count games',
      one: '1 game',
    );
    return 'Lotofácil pool · $_temp0 · $people participants';
  }

  @override
  String poolShareTotal(String total) {
    return 'Total: $total';
  }

  @override
  String poolSharePerPerson(String amount) {
    return 'Each: $amount';
  }

  @override
  String get spendingEyebrow => 'SPENDING CONTROL';

  @override
  String get spendingTitle => 'Spending control';

  @override
  String get spendingStakedThisMonth => 'bet this month';

  @override
  String get spendingSetLimit => 'Set a monthly limit';

  @override
  String get spendingEditLimit => 'Change monthly limit';

  @override
  String get spendingLimitTitle => 'Monthly limit';

  @override
  String get spendingLimitHint => 'E.g. 100';

  @override
  String get spendingLimitRemove => 'Remove';

  @override
  String spendingLeft(String left, String limit) {
    return '$left left of your $limit limit';
  }

  @override
  String spendingOverLimitShort(String over) {
    return '$over over your limit';
  }

  @override
  String spendingOverLimit(String limit, String staked) {
    return 'You\'re over your $limit monthly limit: $staked bet this month.';
  }

  @override
  String get spendingHistoryEyebrow => 'BY MONTH';

  @override
  String spendingMonthLine(int count, String staked, String won) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count games',
      one: '1 game',
    );
    return '$_temp0 · bet $staked · won $won';
  }

  @override
  String get spendingEmpty =>
      'No games marked as played yet. Turn on \"I played this game\" on the games you bet on — scanned receipts are added automatically.';

  @override
  String get spendingResponsible =>
      'Lotteries are entertainment, not investment: over time you\'ll bet more than you win. Only play what you can afford to lose.';

  @override
  String get detailPlayed => 'I played this game';

  @override
  String detailPlayedHint(String cost) {
    return 'Counts toward spending control · $cost';
  }

  @override
  String get save => 'Save';
}
