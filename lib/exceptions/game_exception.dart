class GameGenerationException implements Exception {
  final String message;

  GameGenerationException(this.message);

  @override
  String toString() => message;
}
