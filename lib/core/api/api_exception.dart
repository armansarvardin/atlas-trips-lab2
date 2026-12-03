sealed class ApiException implements Exception {
  const ApiException();
  String get message => switch (this) {
    NoConnectionException() =>
      'No connection. Check your network and try again.',
    UnauthorizedException() => 'Sign-in was rejected. Check your credentials.',
    NotFoundException() => 'This item no longer exists.',
    ClientException(:final status) =>
      'The server rejected the request ($status).',
    ServerException(:final status) => 'Server unavailable ($status).',
    BadResponseException(:final field) => 'Unexpected response: $field.',
    StorageException() => 'Device storage is unavailable.',
  };
}

final class NoConnectionException extends ApiException {
  const NoConnectionException();
}

final class UnauthorizedException extends ApiException {
  const UnauthorizedException();
}

final class NotFoundException extends ApiException {
  const NotFoundException();
}

final class ClientException extends ApiException {
  const ClientException(this.status);
  final int status;
}

final class ServerException extends ApiException {
  const ServerException(this.status);
  final int status;
}

final class BadResponseException extends ApiException {
  const BadResponseException(this.field);
  final String field;
}

final class StorageException extends ApiException {
  const StorageException();
}
