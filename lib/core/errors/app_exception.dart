sealed class AppException implements Exception {
  const AppException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

final class NetworkException extends AppException {
  const NetworkException([
    super.message =
        'Unable to connect. Please check your internet connection and try again.',
  ]);
}

final class TimeoutException extends AppException {
  const TimeoutException([
    super.message = 'The request timed out. Please try again.',
  ]);
}

final class ServerException extends AppException {
  const ServerException(super.message, {super.statusCode});
}

final class NotFoundException extends AppException {
  const NotFoundException([
    super.message = 'The requested product was not found.',
  ]) : super(statusCode: 404);
}

final class ParseException extends AppException {
  const ParseException([
    super.message = 'Received an unexpected response format from the server.',
  ]);
}
