part of 'api_exception.dart';

final class ClientException extends ApiException {
  const ClientException(this.status);
  final int status;
}
