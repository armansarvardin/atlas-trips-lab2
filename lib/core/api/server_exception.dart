part of 'api_exception.dart';

final class ServerException extends ApiException {
  const ServerException(this.status);
  final int status;
}
