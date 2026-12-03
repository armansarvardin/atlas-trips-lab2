import 'api_exception.dart';

typedef Json = Map<String, dynamic>;
T field<T>(Json json, String key, String resource) {
  final value = json[key];
  if (value is T) return value;
  throw BadResponseException('$resource.$key');
}

Json object(dynamic data, String resource) {
  if (data is Json) return data;
  throw BadResponseException(resource);
}

List<T> rows<T>(dynamic data, String resource, T Function(Json) parse) {
  if (data is! List) throw BadResponseException(resource);
  return [for (final row in data) parse(object(row, resource))];
}
