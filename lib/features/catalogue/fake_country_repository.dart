import '../../core/api/api_exception.dart';
import 'currency.dart';
import 'country.dart';
import 'country_repository.dart';

class FakeCountryRepository implements CountryRepository {
  FakeCountryRepository({this.fail = false});
  bool fail;
  static const data = [
    Country(
      code: 'KAZ',
      name: 'Kazakhstan',
      region: 'Asia',
      flag: '🇰🇿',
      capital: 'Astana',
      population: 20000000,
      currency: Currency('KZT', 'Tenge'),
    ),
    Country(
      code: 'JPN',
      name: 'Japan',
      region: 'Asia',
      flag: '🇯🇵',
      capital: 'Tokyo',
      population: 124000000,
      currency: Currency('JPY', 'Yen'),
    ),
    Country(
      code: 'ITA',
      name: 'Italy',
      region: 'Europe',
      flag: '🇮🇹',
      capital: 'Rome',
      population: 59000000,
      currency: Currency('EUR', 'Euro'),
    ),
  ];
  @override
  Future<CountryPage> search(String query, String region) async {
    if (fail) throw const NoConnectionException();
    return (
      items: data
          .where(
            (c) => query.isEmpty
                ? c.region == region
                : c.name.toLowerCase().contains(query.toLowerCase()),
          )
          .toList(),
      stale: false,
    );
  }
}
