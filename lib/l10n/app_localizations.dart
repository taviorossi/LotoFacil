import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_pt.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es'),
    Locale('pt')
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Lotofácil Pro'**
  String get appTitle;

  /// Home screen title
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// Games tab title
  ///
  /// In en, this message translates to:
  /// **'Games'**
  String get games;

  /// Statistics tab title
  ///
  /// In en, this message translates to:
  /// **'Statistics'**
  String get statistics;

  /// More tab title
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get more;

  /// No description provided for @generateGame.
  ///
  /// In en, this message translates to:
  /// **'GENERATE GAME'**
  String get generateGame;

  /// No description provided for @generateMultiple.
  ///
  /// In en, this message translates to:
  /// **'MULTIPLE'**
  String get generateMultiple;

  /// No description provided for @generateMultipleGames.
  ///
  /// In en, this message translates to:
  /// **'Generate Multiple Games'**
  String get generateMultipleGames;

  /// No description provided for @gamesGenerated.
  ///
  /// In en, this message translates to:
  /// **'{count} games generated successfully!'**
  String gamesGenerated(int count);

  /// No description provided for @gameGenerated.
  ///
  /// In en, this message translates to:
  /// **'Game generated successfully!'**
  String get gameGenerated;

  /// No description provided for @quantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get quantity;

  /// No description provided for @numbers.
  ///
  /// In en, this message translates to:
  /// **'numbers'**
  String get numbers;

  /// No description provided for @filters.
  ///
  /// In en, this message translates to:
  /// **'Advanced Filters'**
  String get filters;

  /// No description provided for @fixedNumbers.
  ///
  /// In en, this message translates to:
  /// **'Fixed Numbers (Stubborn)'**
  String get fixedNumbers;

  /// No description provided for @fixedNumbersDescription.
  ///
  /// In en, this message translates to:
  /// **'These numbers will ALWAYS appear in games.'**
  String get fixedNumbersDescription;

  /// No description provided for @excludedNumbers.
  ///
  /// In en, this message translates to:
  /// **'Excluded Numbers'**
  String get excludedNumbers;

  /// No description provided for @excludedNumbersDescription.
  ///
  /// In en, this message translates to:
  /// **'These numbers will NEVER appear in games.'**
  String get excludedNumbersDescription;

  /// No description provided for @clearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear Filters'**
  String get clearFilters;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @adjustFilters.
  ///
  /// In en, this message translates to:
  /// **'Adjust filters to have at least {needed} numbers available'**
  String adjustFilters(int needed);

  /// No description provided for @strategy.
  ///
  /// In en, this message translates to:
  /// **'Strategy'**
  String get strategy;

  /// No description provided for @conservative.
  ///
  /// In en, this message translates to:
  /// **'Conservative'**
  String get conservative;

  /// No description provided for @balanced.
  ///
  /// In en, this message translates to:
  /// **'Balanced'**
  String get balanced;

  /// No description provided for @aggressive.
  ///
  /// In en, this message translates to:
  /// **'Aggressive'**
  String get aggressive;

  /// No description provided for @coverage.
  ///
  /// In en, this message translates to:
  /// **'Coverage'**
  String get coverage;

  /// No description provided for @mlBased.
  ///
  /// In en, this message translates to:
  /// **'AI Based'**
  String get mlBased;

  /// No description provided for @generatedGames.
  ///
  /// In en, this message translates to:
  /// **'Generated Games ({count})'**
  String generatedGames(int count);

  /// No description provided for @noGames.
  ///
  /// In en, this message translates to:
  /// **'No games generated yet'**
  String get noGames;

  /// No description provided for @checkGames.
  ///
  /// In en, this message translates to:
  /// **'Check games'**
  String get checkGames;

  /// No description provided for @clearChecks.
  ///
  /// In en, this message translates to:
  /// **'Clear checks'**
  String get clearChecks;

  /// No description provided for @checkWithContest.
  ///
  /// In en, this message translates to:
  /// **'Games checked with contest {number}'**
  String checkWithContest(int number);

  /// No description provided for @updateStatistics.
  ///
  /// In en, this message translates to:
  /// **'Update statistics to get the latest result'**
  String get updateStatistics;

  /// No description provided for @selectContest.
  ///
  /// In en, this message translates to:
  /// **'Select Contest'**
  String get selectContest;

  /// No description provided for @contest.
  ///
  /// In en, this message translates to:
  /// **'Contest {number}'**
  String contest(int number);

  /// No description provided for @noContestsAvailable.
  ///
  /// In en, this message translates to:
  /// **'No contests available'**
  String get noContestsAvailable;

  /// No description provided for @couldNotLoadContests.
  ///
  /// In en, this message translates to:
  /// **'Could not load contests'**
  String get couldNotLoadContests;

  /// No description provided for @detailedStatistics.
  ///
  /// In en, this message translates to:
  /// **'Detailed statistics'**
  String get detailedStatistics;

  /// No description provided for @howAIThinks.
  ///
  /// In en, this message translates to:
  /// **'How does AI think?'**
  String get howAIThinks;

  /// No description provided for @howAIThinksDescription.
  ///
  /// In en, this message translates to:
  /// **'The model analyzes the last 100 draws. Numbers that come out more often recently gain more weight (Temporal Decay). With each new contest processed, it adjusts probabilities to suggest the hottest numbers of the moment.'**
  String get howAIThinksDescription;

  /// No description provided for @understood.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get understood;

  /// No description provided for @exportImport.
  ///
  /// In en, this message translates to:
  /// **'Export/Import'**
  String get exportImport;

  /// No description provided for @export.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get export;

  /// No description provided for @import.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get import;

  /// No description provided for @exportSuccess.
  ///
  /// In en, this message translates to:
  /// **'Games exported successfully!'**
  String get exportSuccess;

  /// No description provided for @importSuccess.
  ///
  /// In en, this message translates to:
  /// **'Games imported successfully!'**
  String get importSuccess;

  /// No description provided for @exportError.
  ///
  /// In en, this message translates to:
  /// **'Error exporting games'**
  String get exportError;

  /// No description provided for @importError.
  ///
  /// In en, this message translates to:
  /// **'Error importing games'**
  String get importError;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @lightMode.
  ///
  /// In en, this message translates to:
  /// **'Light Mode'**
  String get lightMode;

  /// No description provided for @darkMode.
  ///
  /// In en, this message translates to:
  /// **'Dark Mode'**
  String get darkMode;

  /// No description provided for @systemMode.
  ///
  /// In en, this message translates to:
  /// **'Follow System'**
  String get systemMode;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @portuguese.
  ///
  /// In en, this message translates to:
  /// **'Portuguese'**
  String get portuguese;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @spanish.
  ///
  /// In en, this message translates to:
  /// **'Spanish'**
  String get spanish;

  /// No description provided for @wheelGenerator.
  ///
  /// In en, this message translates to:
  /// **'Generate Wheel System'**
  String get wheelGenerator;

  /// No description provided for @abbreviatedWheel.
  ///
  /// In en, this message translates to:
  /// **'Abbreviated Wheel'**
  String get abbreviatedWheel;

  /// No description provided for @fullWheel.
  ///
  /// In en, this message translates to:
  /// **'Full Wheel'**
  String get fullWheel;

  /// No description provided for @maxGames.
  ///
  /// In en, this message translates to:
  /// **'Max Games'**
  String get maxGames;

  /// No description provided for @selectNumbers.
  ///
  /// In en, this message translates to:
  /// **'Select numbers for the wheel'**
  String get selectNumbers;

  /// No description provided for @attention.
  ///
  /// In en, this message translates to:
  /// **'Attention!'**
  String get attention;

  /// No description provided for @fullWheelWillGenerate.
  ///
  /// In en, this message translates to:
  /// **'Full wheel will generate {count} games.'**
  String fullWheelWillGenerate(int count);

  /// No description provided for @considerAbbreviated.
  ///
  /// In en, this message translates to:
  /// **'This might be too much! Consider using abbreviated wheel.'**
  String get considerAbbreviated;

  /// No description provided for @wheelGeneratedSuccess.
  ///
  /// In en, this message translates to:
  /// **'{type} wheel generated successfully!'**
  String wheelGeneratedSuccess(String type);

  /// No description provided for @abbreviated.
  ///
  /// In en, this message translates to:
  /// **'abbreviated'**
  String get abbreviated;

  /// No description provided for @full.
  ///
  /// In en, this message translates to:
  /// **'full'**
  String get full;

  /// No description provided for @aboutPatterns.
  ///
  /// In en, this message translates to:
  /// **'About Patterns'**
  String get aboutPatterns;

  /// No description provided for @patternsDescription.
  ///
  /// In en, this message translates to:
  /// **'This analysis identifies frequent patterns in historical Lotofácil results, such as sequences, clusters, and number pairs that appear together frequently. Use this information to create more strategic games.'**
  String get patternsDescription;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @information.
  ///
  /// In en, this message translates to:
  /// **'Information'**
  String get information;

  /// No description provided for @error.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get error;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try Again'**
  String get tryAgain;

  /// No description provided for @noConnection.
  ///
  /// In en, this message translates to:
  /// **'No internet connection'**
  String get noConnection;

  /// No description provided for @connectionTimeout.
  ///
  /// In en, this message translates to:
  /// **'Connection timeout'**
  String get connectionTimeout;

  /// No description provided for @errorLoadingData.
  ///
  /// In en, this message translates to:
  /// **'Error loading data'**
  String get errorLoadingData;

  /// No description provided for @anErrorOccurred.
  ///
  /// In en, this message translates to:
  /// **'An error occurred'**
  String get anErrorOccurred;

  /// No description provided for @duplicateGame.
  ///
  /// In en, this message translates to:
  /// **'Duplicate game. Try again.'**
  String get duplicateGame;

  /// No description provided for @similarGame.
  ///
  /// In en, this message translates to:
  /// **'Game too similar. Try again.'**
  String get similarGame;

  /// No description provided for @insufficientNumbers.
  ///
  /// In en, this message translates to:
  /// **'Insufficient numbers available'**
  String get insufficientNumbers;

  /// No description provided for @selectMoreNumbers.
  ///
  /// In en, this message translates to:
  /// **'Select more numbers'**
  String get selectMoreNumbers;

  /// No description provided for @quantityBetween.
  ///
  /// In en, this message translates to:
  /// **'Quantity must be between 15 and 20'**
  String get quantityBetween;

  /// No description provided for @fullWheelTooMany.
  ///
  /// In en, this message translates to:
  /// **'Full wheel would generate too many games. Use abbreviated wheel or select fewer numbers.'**
  String get fullWheelTooMany;

  /// No description provided for @fixedExcludedSame.
  ///
  /// In en, this message translates to:
  /// **'Fixed and excluded numbers cannot be the same'**
  String get fixedExcludedSame;

  /// No description provided for @fixedExceedsQuantity.
  ///
  /// In en, this message translates to:
  /// **'Number of fixed numbers exceeds game size'**
  String get fixedExceedsQuantity;

  /// No description provided for @noNumbersAvailable.
  ///
  /// In en, this message translates to:
  /// **'No numbers available for selection'**
  String get noNumbersAvailable;

  /// No description provided for @errorImportingJSON.
  ///
  /// In en, this message translates to:
  /// **'Error importing JSON file'**
  String get errorImportingJSON;

  /// No description provided for @errorImportingCSV.
  ///
  /// In en, this message translates to:
  /// **'Error importing CSV file'**
  String get errorImportingCSV;

  /// No description provided for @needHistoricalResults.
  ///
  /// In en, this message translates to:
  /// **'Historical results are needed for simulation'**
  String get needHistoricalResults;

  /// No description provided for @availableNumbers.
  ///
  /// In en, this message translates to:
  /// **'Available Numbers'**
  String get availableNumbers;

  /// No description provided for @insufficientNumbersWarning.
  ///
  /// In en, this message translates to:
  /// **'Warning: Insufficient Numbers'**
  String get insufficientNumbersWarning;

  /// No description provided for @available.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get available;

  /// No description provided for @needed.
  ///
  /// In en, this message translates to:
  /// **'Needed'**
  String get needed;

  /// No description provided for @attentionFilters.
  ///
  /// In en, this message translates to:
  /// **'Attention: With these filters, only {available} numbers will be available, but you need {needed}. Enable other filters or reduce the game quantity.'**
  String attentionFilters(int available, int needed);

  /// No description provided for @quantityOfNumbers.
  ///
  /// In en, this message translates to:
  /// **'Number Quantity'**
  String get quantityOfNumbers;

  /// No description provided for @generationStrategy.
  ///
  /// In en, this message translates to:
  /// **'Generation Strategy'**
  String get generationStrategy;

  /// No description provided for @chooseStrategy.
  ///
  /// In en, this message translates to:
  /// **'Choose how numbers will be selected'**
  String get chooseStrategy;

  /// No description provided for @recentGames.
  ///
  /// In en, this message translates to:
  /// **'Recent Games'**
  String get recentGames;

  /// No description provided for @totalGames.
  ///
  /// In en, this message translates to:
  /// **'Total Games'**
  String get totalGames;

  /// No description provided for @wins.
  ///
  /// In en, this message translates to:
  /// **'Wins'**
  String get wins;

  /// No description provided for @bestScore.
  ///
  /// In en, this message translates to:
  /// **'Best Score'**
  String get bestScore;

  /// No description provided for @myGames.
  ///
  /// In en, this message translates to:
  /// **'My Games'**
  String get myGames;

  /// No description provided for @emptyStateNoGamesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Use the buttons above to generate your games'**
  String get emptyStateNoGamesSubtitle;

  /// No description provided for @emptyStateNoSearchResults.
  ///
  /// In en, this message translates to:
  /// **'No games found'**
  String get emptyStateNoSearchResults;

  /// No description provided for @emptyStateNoSearchResultsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Try adjusting filters or search'**
  String get emptyStateNoSearchResultsSubtitle;

  /// No description provided for @emptyStateClearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear Filters'**
  String get emptyStateClearFilters;

  /// No description provided for @emptyStateNoData.
  ///
  /// In en, this message translates to:
  /// **'No data available'**
  String get emptyStateNoData;

  /// No description provided for @emptyStateNoDataSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Refresh to load the latest data'**
  String get emptyStateNoDataSubtitle;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// No description provided for @selectTheme.
  ///
  /// In en, this message translates to:
  /// **'Select Theme'**
  String get selectTheme;

  /// No description provided for @hapticFeedback.
  ///
  /// In en, this message translates to:
  /// **'Haptic Feedback'**
  String get hapticFeedback;

  /// No description provided for @hapticFeedbackDescription.
  ///
  /// In en, this message translates to:
  /// **'Vibration when touching elements'**
  String get hapticFeedbackDescription;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// No description provided for @appDescription.
  ///
  /// In en, this message translates to:
  /// **'Statistics-based game generator'**
  String get appDescription;

  /// No description provided for @version.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get version;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get loading;

  /// No description provided for @actions.
  ///
  /// In en, this message translates to:
  /// **'Actions'**
  String get actions;

  /// No description provided for @settingsAndPreferences.
  ///
  /// In en, this message translates to:
  /// **'Settings and preferences'**
  String get settingsAndPreferences;

  /// No description provided for @shareAndImportGames.
  ///
  /// In en, this message translates to:
  /// **'Share and import games'**
  String get shareAndImportGames;

  /// No description provided for @chooseContestToCheck.
  ///
  /// In en, this message translates to:
  /// **'Choose contest to check games'**
  String get chooseContestToCheck;

  /// No description provided for @mlAnalytics.
  ///
  /// In en, this message translates to:
  /// **'Machine Learning & Analytics'**
  String get mlAnalytics;

  /// No description provided for @mlPerformance.
  ///
  /// In en, this message translates to:
  /// **'ML Performance'**
  String get mlPerformance;

  /// No description provided for @mlPerformanceDescription.
  ///
  /// In en, this message translates to:
  /// **'History and prediction metrics'**
  String get mlPerformanceDescription;

  /// No description provided for @strategyComparison.
  ///
  /// In en, this message translates to:
  /// **'Strategy Comparison'**
  String get strategyComparison;

  /// No description provided for @strategyComparisonDescription.
  ///
  /// In en, this message translates to:
  /// **'Performance analysis by strategy'**
  String get strategyComparisonDescription;

  /// No description provided for @correlationAnalysis.
  ///
  /// In en, this message translates to:
  /// **'Correlation Analysis'**
  String get correlationAnalysis;

  /// No description provided for @correlationAnalysisDescription.
  ///
  /// In en, this message translates to:
  /// **'Correlations between numbers'**
  String get correlationAnalysisDescription;

  /// No description provided for @patternPredictions.
  ///
  /// In en, this message translates to:
  /// **'Pattern Predictions'**
  String get patternPredictions;

  /// No description provided for @patternPredictionsDescription.
  ///
  /// In en, this message translates to:
  /// **'Predicted patterns for next draws'**
  String get patternPredictionsDescription;

  /// No description provided for @hot.
  ///
  /// In en, this message translates to:
  /// **'Hot'**
  String get hot;

  /// No description provided for @cold.
  ///
  /// In en, this message translates to:
  /// **'Cold'**
  String get cold;

  /// No description provided for @numberThermometer.
  ///
  /// In en, this message translates to:
  /// **'Number Thermometer'**
  String get numberThermometer;

  /// No description provided for @intelligenceXRay.
  ///
  /// In en, this message translates to:
  /// **'Intelligence X-Ray'**
  String get intelligenceXRay;

  /// No description provided for @trainingModel.
  ///
  /// In en, this message translates to:
  /// **'TRAINING MODEL...'**
  String get trainingModel;

  /// No description provided for @modelUpdated.
  ///
  /// In en, this message translates to:
  /// **'MODEL UPDATED'**
  String get modelUpdated;

  /// No description provided for @contestLabel.
  ///
  /// In en, this message translates to:
  /// **'Contest:'**
  String get contestLabel;

  /// No description provided for @confidence.
  ///
  /// In en, this message translates to:
  /// **'CONFIDENCE'**
  String get confidence;

  /// No description provided for @numberLabel.
  ///
  /// In en, this message translates to:
  /// **'Number'**
  String get numberLabel;

  /// No description provided for @probability.
  ///
  /// In en, this message translates to:
  /// **'Prob:'**
  String get probability;

  /// No description provided for @processing.
  ///
  /// In en, this message translates to:
  /// **'PROCESSING...'**
  String get processing;

  /// No description provided for @replayLearning.
  ///
  /// In en, this message translates to:
  /// **'REPLAY LEARNING'**
  String get replayLearning;

  /// No description provided for @sortBy.
  ///
  /// In en, this message translates to:
  /// **'Sort by:'**
  String get sortBy;

  /// No description provided for @date.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get date;

  /// No description provided for @points.
  ///
  /// In en, this message translates to:
  /// **'Points'**
  String get points;

  /// No description provided for @numbersLabel.
  ///
  /// In en, this message translates to:
  /// **'Numbers'**
  String get numbersLabel;

  /// No description provided for @quality.
  ///
  /// In en, this message translates to:
  /// **'Quality'**
  String get quality;

  /// No description provided for @showHighQualityOnly.
  ///
  /// In en, this message translates to:
  /// **'Show only high quality games (≥65)'**
  String get showHighQualityOnly;

  /// No description provided for @showCoverageAnalysis.
  ///
  /// In en, this message translates to:
  /// **'Show coverage analysis'**
  String get showCoverageAnalysis;

  /// No description provided for @searchByNumbers.
  ///
  /// In en, this message translates to:
  /// **'Search by numbers...'**
  String get searchByNumbers;

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @lastResult.
  ///
  /// In en, this message translates to:
  /// **'Last result'**
  String get lastResult;

  /// No description provided for @selectContestLabel.
  ///
  /// In en, this message translates to:
  /// **'Select contest'**
  String get selectContestLabel;

  /// No description provided for @gamesLabel.
  ///
  /// In en, this message translates to:
  /// **'game'**
  String get gamesLabel;

  /// No description provided for @gamesLabelPlural.
  ///
  /// In en, this message translates to:
  /// **'games'**
  String get gamesLabelPlural;

  /// No description provided for @csvHeader.
  ///
  /// In en, this message translates to:
  /// **'Game,Numbers,Creation Date,Points,Contest'**
  String get csvHeader;

  /// No description provided for @pdfTitle.
  ///
  /// In en, this message translates to:
  /// **'My Lotofácil Games'**
  String get pdfTitle;

  /// No description provided for @pdfTotalGames.
  ///
  /// In en, this message translates to:
  /// **'Total games:'**
  String get pdfTotalGames;

  /// No description provided for @pdfGeneratedBy.
  ///
  /// In en, this message translates to:
  /// **'Generated by LotoGenius'**
  String get pdfGeneratedBy;

  /// No description provided for @pdfNumbers.
  ///
  /// In en, this message translates to:
  /// **'Numbers'**
  String get pdfNumbers;

  /// No description provided for @pdfContest.
  ///
  /// In en, this message translates to:
  /// **'Contest'**
  String get pdfContest;

  /// App subtitle on splash screen
  ///
  /// In en, this message translates to:
  /// **'Smart Game Generator'**
  String get appSubtitle;

  /// Loading local data message
  ///
  /// In en, this message translates to:
  /// **'Loading local data...'**
  String get loadingLocalData;

  /// Loading statistics message
  ///
  /// In en, this message translates to:
  /// **'Loading statistics...'**
  String get loadingStatistics;

  /// Finalizing loading message
  ///
  /// In en, this message translates to:
  /// **'Finalizing...'**
  String get finalizing;

  /// Error during loading message
  ///
  /// In en, this message translates to:
  /// **'Error loading. Continuing...'**
  String get loadingError;

  /// Notifications section title
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// Notifications description
  ///
  /// In en, this message translates to:
  /// **'Enable all notifications'**
  String get notificationsDescription;

  /// Contest reminders title
  ///
  /// In en, this message translates to:
  /// **'Contest Reminders'**
  String get contestReminders;

  /// Contest reminders description
  ///
  /// In en, this message translates to:
  /// **'Notify before draws'**
  String get contestRemindersDescription;

  /// Reminder time label
  ///
  /// In en, this message translates to:
  /// **'Reminder Time'**
  String get reminderTime;

  /// New results notifications title
  ///
  /// In en, this message translates to:
  /// **'New Results'**
  String get newResults;

  /// New results notifications description
  ///
  /// In en, this message translates to:
  /// **'Notify when there are new results'**
  String get newResultsDescription;

  /// Prize notifications title
  ///
  /// In en, this message translates to:
  /// **'Prize Notifications'**
  String get prizeNotifications;

  /// Prize notifications description
  ///
  /// In en, this message translates to:
  /// **'Notify when your games win'**
  String get prizeNotificationsDescription;

  /// Tooltip to toggle theme
  ///
  /// In en, this message translates to:
  /// **'Toggle theme'**
  String get toggleTheme;

  /// Tooltip to update statistics from API
  ///
  /// In en, this message translates to:
  /// **'Update statistics from API'**
  String get updateStatisticsAPI;

  /// Advanced filters button format
  ///
  /// In en, this message translates to:
  /// **'Advanced Filters ({fixed} Fixed, {excluded} Excluded)'**
  String filtersAdvancedFormat(int fixed, int excluded);

  /// Game count
  ///
  /// In en, this message translates to:
  /// **'{count} games'**
  String gameCount(int count);

  /// Title for sharing games
  ///
  /// In en, this message translates to:
  /// **'My Lotofácil Games:\n\n'**
  String get shareGamesTitle;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en', 'es', 'pt'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {


  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en': return AppLocalizationsEn();
    case 'es': return AppLocalizationsEs();
    case 'pt': return AppLocalizationsPt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.'
  );
}
