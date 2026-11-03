/// Why a generation request could not produce a usable game. The UI maps
/// each code to a localized message.
enum GameGenerationError {
  /// Every candidate was a duplicate of, or too close to, an existing game.
  tooSimilar,

  /// The selected filters leave no valid combination.
  filtersTooRestrictive,
}

class GameGenerationException implements Exception {
  final String message;
  final GameGenerationError? code;

  GameGenerationException(this.message, {this.code});

  @override
  String toString() => message;
}
