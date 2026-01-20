class ApiException implements Exception {
  final String message;
  final int? statusCode;

  ApiException(this.message, [this.statusCode]);

  @override
  String toString() => message;
}

class NetworkException extends ApiException {
  NetworkException([String? message]) : super(message ?? 'Erro de conexão. Verifique sua internet.');
}

class TimeoutException extends ApiException {
  TimeoutException([String? message]) : super(message ?? 'Tempo de conexão esgotado.');
}
