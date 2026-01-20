# LotoGenius

A smart Flutter application for the Brazilian Lotofácil lottery. Features a local Machine Learning engine with real-time visualization, statistical analysis (hot/cold numbers), and advanced pattern filtering.

## Description

**LotoGenius** is an intelligent application for generating Lotofácil lottery games based on advanced statistics and multiple generation strategies. The app uses machine learning, genetic algorithms, Monte Carlo simulation, and pattern analysis to help users create more strategic game combinations.

## Features

### Core Features
- **Game Generation**: Select quantity of numbers (15-20) and generate single or multiple games
- **Multiple Generation Strategies**: Various algorithms including genetic algorithm, Monte Carlo simulation, wheel generator, and pattern-based generation
- **Statistics Analysis**: 
  - Hot and cold number tracking
  - Trend analysis
  - Position analysis
  - Coverage analysis
  - Diversity analysis
  - Gap analysis

### Advanced Intelligence
- **Machine Learning Predictor**: Local ML engine for number prediction
- **Pattern Recognition**: Advanced pattern analysis and filtering
- **Game Quality Analyzer**: Quality scoring for generated games
- **Prize Calculator**: Calculate potential prizes for your games
- **Smart Filters**:
  - Fixed numbers (Teimosinha/Anchor numbers)
  - Excluded numbers
  - Pattern-based filtering

### User Experience
- **Game Persistence**: Automatically save and load generated games
- **Export/Import**: Share games via PDF, text, or QR codes
- **Result Checking**: Compare games against lottery results
- **Real-time Visualization**: Charts and graphs for statistical data
- **Dark/Light Theme**: Support for both themes with theme persistence
- **Haptic Feedback**: Vibration feedback for better interaction
- **Modern UI**: Intuitive and beautiful interface with animations

### Statistics & Analytics
- Historical data analysis
- Number frequency tracking
- Contest selector to view specific draw results
- Visual statistics display with charts

## Getting Started

### Prerequisites
- Flutter SDK (>=3.0.0)
- Dart SDK
- Android Studio / Xcode (for mobile development)

### Installation

1. Clone the repository:
```bash
git clone <repository-url>
cd LotoFacilRepo
```

2. Install dependencies:
```bash
flutter pub get
```

3. Run the application:
```bash
flutter run
```

## Project Structure

```
lib/
├── exceptions/          # Custom exception classes
├── models/              # Data models (Game, LotteryResult, PrizeInfo, etc.)
├── providers/           # State management (GameProvider, StatisticsProvider, ThemeProvider)
├── screens/             # Application screens
│   └── tabs/           # Tab screens (Games, Home, Statistics, More)
├── services/            # Business logic services
│   ├── coverage_analyzer.dart
│   ├── diversity_analyzer.dart
│   ├── export_service.dart
│   ├── game_quality_analyzer.dart
│   ├── genetic_algorithm.dart
│   ├── lottery_api_service.dart
│   ├── lotofacil_service.dart
│   ├── ml_predictor.dart
│   ├── monte_carlo.dart
│   ├── pattern_analyzer.dart
│   └── statistics_service.dart
├── theme/               # App theme configuration
├── widgets/             # Reusable UI components
│   └── animations/     # Animation widgets
└── main.dart            # Application entry point
```

## How to Use

1. **Generate a Game**:
   - Select the number of numbers (15-20) using the slider
   - Choose a generation strategy
   - Click "Gerar Jogo" to create a single game
   - Or click "Múltiplos" to generate 5, 10, or 15 games at once

2. **Apply Filters**:
   - Set fixed numbers that should always appear
   - Exclude specific numbers
   - Apply pattern-based filters

3. **View Statistics**:
   - Access the Statistics tab to see hot/cold numbers
   - View trend analysis and patterns
   - Check historical data

4. **Export Games**:
   - Use the export feature to save games as PDF or text
   - Generate QR codes for easy sharing
   - Import previously saved games

## Dependencies

- `provider` - State management
- `shared_preferences` - Local storage
- `share_plus` - Share functionality
- `http` - API calls
- `pdf` - PDF generation
- `qr_flutter` - QR code generation
- `fl_chart` - Charts and graphs
- `connectivity_plus` - Network status
- `flutter_local_notifications` - Local notifications

## License

This project is not published (`publish_to: 'none'`).

## Version

1.0.0+1
