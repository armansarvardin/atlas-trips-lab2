import 'country.dart';

typedef CountryPage = ({List<Country> items, bool stale});

abstract interface class CountryRepository {
  Future<CountryPage> search(String query, String region);
}
