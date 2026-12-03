import '../../core/api/json_fields.dart';

class Currency {
  const Currency(this.code, this.name);
  final String? code;
  final String? name;
  factory Currency.fromJson(Json j) => Currency(
    field<String?>(j, 'code', 'country.currencies'),
    field<String?>(j, 'name', 'country.currencies'),
  );
  Json toJson() => {'code': code, 'name': name};
  Currency copyWith({String? code, String? name}) =>
      Currency(code ?? this.code, name ?? this.name);
}
