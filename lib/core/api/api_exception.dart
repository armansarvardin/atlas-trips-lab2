part 'no_connection_exception.dart';
part 'unauthorized_exception.dart';
part 'not_found_exception.dart';
part 'client_exception.dart';
part 'server_exception.dart';
part 'bad_response_exception.dart';
part 'storage_exception.dart';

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
