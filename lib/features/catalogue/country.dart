import '../../core/api/json_fields.dart';
import 'currency.dart';

class Country {
  const Country({
    required this.code,
    required this.name,
    required this.region,
    required this.population,
    required this.flag,
    this.capital,
    this.currency,
  });
  final String code, name, region, flag;
  final int population;
  final String? capital;
  final Currency? currency;
  factory Country.fromJson(Json j) {
    final currencies = field<List?>(j, 'currencies', 'country');
    return Country(
      code: field<String>(j, 'alpha3Code', 'country'),
      name: field<String>(j, 'name', 'country'),
      region: field<String>(j, 'region', 'country'),
      population: field<num>(j, 'population', 'country').toInt(),
      flag: field<String?>(j, 'flag', 'country') ?? '🌍',
      capital: field<String?>(j, 'capital', 'country'),
      currency: currencies == null || currencies.isEmpty
          ? null
          : Currency.fromJson(
              object(currencies.first, 'country.currencies[0]'),
            ),
    );
  }
  Json toJson() => {
    'alpha3Code': code,
    'name': name,
    'region': region,
    'population': population,
    'flag': flag,
    'capital': capital,
    'currencies': [if (currency case final c?) c.toJson()],
  };
  Country copyWith({
    String? name,
    String? region,
    String? code,
    String? flag,
    int? population,
    String? capital,
    Currency? currency,
  }) => Country(
    code: code ?? this.code,
    name: name ?? this.name,
    region: region ?? this.region,
    flag: flag ?? this.flag,
    population: population ?? this.population,
    capital: capital ?? this.capital,
    currency: currency ?? this.currency,
  );
}
