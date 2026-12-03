part of 'api_exception.dart';

final class BadResponseException extends ApiException {
  const BadResponseException(this.field);
  final String field;
}
