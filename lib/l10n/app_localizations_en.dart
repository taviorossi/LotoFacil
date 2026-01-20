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
  String get fixedNumbersDescription => 'These numbers will ALWAYS appear in games.';

  @override
  String get excludedNumbers => 'Excluded Numbers';

  @override
  String get excludedNumbersDescription => 'These numbers will NEVER appear in games.';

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
  String get mlBased => 'AI Based';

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
  String get howAIThinks => 'How does AI think?';

  @override
  String get howAIThinksDescription => 'The model analyzes the last 100 draws. Numbers that come out more often recently gain more weight (Temporal Decay). With each new contest processed, it adjusts probabilities to suggest the hottest numbers of the moment.';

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
  String get considerAbbreviated => 'This might be too much! Consider using abbreviated wheel.';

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
  String get patternsDescription => 'This analysis identifies frequent patterns in historical Lotofácil results, such as sequences, clusters, and number pairs that appear together frequently. Use this information to create more strategic games.';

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
  String get fullWheelTooMany => 'Full wheel would generate too many games. Use abbreviated wheel or select fewer numbers.';

  @override
  String get fixedExcludedSame => 'Fixed and excluded numbers cannot be the same';

  @override
  String get fixedExceedsQuantity => 'Number of fixed numbers exceeds game size';

  @override
  String get noNumbersAvailable => 'No numbers available for selection';

  @override
  String get errorImportingJSON => 'Error importing JSON file';

  @override
  String get errorImportingCSV => 'Error importing CSV file';

  @override
  String get needHistoricalResults => 'Historical results are needed for simulation';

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
  String get emptyStateNoGamesSubtitle => 'Use the buttons above to generate your games';

  @override
  String get emptyStateNoSearchResults => 'No games found';

  @override
  String get emptyStateNoSearchResultsSubtitle => 'Try adjusting filters or search';

  @override
  String get emptyStateClearFilters => 'Clear Filters';

  @override
  String get emptyStateNoData => 'No data available';

  @override
  String get emptyStateNoDataSubtitle => 'Refresh to load the latest data';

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
  String get mlAnalytics => 'Machine Learning & Analytics';

  @override
  String get mlPerformance => 'ML Performance';

  @override
  String get mlPerformanceDescription => 'History and prediction metrics';

  @override
  String get strategyComparison => 'Strategy Comparison';

  @override
  String get strategyComparisonDescription => 'Performance analysis by strategy';

  @override
  String get correlationAnalysis => 'Correlation Analysis';

  @override
  String get correlationAnalysisDescription => 'Correlations between numbers';

  @override
  String get patternPredictions => 'Pattern Predictions';

  @override
  String get patternPredictionsDescription => 'Predicted patterns for next draws';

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
  String get quality => 'Quality';

  @override
  String get showHighQualityOnly => 'Show only high quality games (≥65)';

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
}
