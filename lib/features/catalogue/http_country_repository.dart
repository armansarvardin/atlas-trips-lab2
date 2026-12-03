import 'dart:io';

import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import '../../core/api/json_fields.dart';
import 'country.dart';
import 'country_repository.dart';
import 'country_cache.dart';

class HttpCountryRepository implements CountryRepository {
  HttpCountryRepository(this.api, this.cache);
  final ApiClient api;
  final CountryCache cache;
  @override
  Future<CountryPage> search(String query, String region) async {
    final key = query.trim().toLowerCase();
    final path = key.isEmpty ? '/region/${region.toLowerCase()}' : '/name/$key';
    try {
      List<Country> items;
      try {
        items = rows(
          await api.request('GET', path),
          'countries',
          Country.fromJson,
        );
      } on NotFoundException {
        items = [];
      }
      try {
        await cache.save(path, items);
      } on FileSystemException {
        return (items: items, stale: false);
      }
      return (items: items, stale: false);
    } on NoConnectionException {
      final saved = await cache.load(path);
      if (saved == null) rethrow;
      return (items: saved, stale: true);
    }
  }
}
