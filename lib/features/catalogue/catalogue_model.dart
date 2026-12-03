import '../../core/list_model.dart';
import 'country.dart';
import 'country_repository.dart';

class CatalogueModel extends ListModel<Country> {
  CatalogueModel(this.repo, this.region);
  final CountryRepository repo;
  String region;
  String query = '';
  bool stale = false;
  Future<void> load({String? search, String? filter}) {
    query = search?.trim() ?? query;
    region = filter ?? region;
    bool cached = false;
    return fetch(() async {
      final page = await repo.search(query, region);
      cached = page.stale;
      return page.items;
    }, onAccepted: () => stale = cached);
  }
}
