import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:atlas_trips/core/api/api_client.dart';
import 'package:atlas_trips/core/api/api_exception.dart';
import 'package:atlas_trips/features/catalogue/catalogue_model.dart';
import 'package:atlas_trips/features/catalogue/country.dart';
import 'package:atlas_trips/features/catalogue/country_cache.dart';
import 'package:atlas_trips/features/catalogue/country_repository.dart';
import 'package:atlas_trips/features/catalogue/currency.dart';
import 'package:atlas_trips/features/catalogue/fake_country_repository.dart';
import 'package:atlas_trips/features/catalogue/http_country_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

class MemoryCache extends Fake implements CountryCache {
  final data = <String, List<Country>>{};
  @override
  Future<void> save(String key, List<Country> items) async {
    data[key] = items;
  }

  @override
  Future<List<Country>?> load(String key) async => data[key];
}

class DeferredCountries implements CountryRepository {
  final requests = <Completer<CountryPage>>[];
  @override
  Future<CountryPage> search(String query, String region) {
    final ticket = Completer<CountryPage>();
    requests.add(ticket);
    return ticket.future;
  }
}

void main() {
  final c = FakeCountryRepository.data.first;
  test('currency round-trips and nullable values survive', () {
    expect(Currency.fromJson(c.currency!.toJson()).code, 'KZT');
    expect(Currency.fromJson({'code': null, 'name': null}).name, isNull);
    expect(
      () => Currency.fromJson({'code': 42}),
      throwsA(isA<BadResponseException>()),
    );
  });
  test('country round-trips nested currency and numeric population', () {
    expect(Country.fromJson(c.toJson()).toJson(), c.toJson());
    expect(
      Country.fromJson({...c.toJson(), 'population': 20.0, 'capital': null})
          .population,
      20,
    );
  });
  test(
    'invalid country identifies the field',
    () => expect(
      () => Country.fromJson({...c.toJson(), 'population': '20'}),
      throwsA(
        isA<BadResponseException>().having(
          (e) => e.field,
          'field',
          'country.population',
        ),
      ),
    ),
  );
  test('catalogue normalizes query and reports empty results', () async {
    final m = CatalogueModel(FakeCountryRepository(), 'Asia');
    await m.load();
    expect(m.items, hasLength(2));
    await m.load(search: ' Japan ');
    expect(m.items.single.code, 'JPN');
    await m.load(search: 'Atlantis');
    expect(m.items, isEmpty);
    expect(m.error, isNull);
  });
  test('failed catalogue stops loading; retry recovers', () async {
    final r = FakeCountryRepository(fail: true), m = CatalogueModel(r, 'Asia');
    await m.load();
    expect(m.loading, false);
    expect(m.error, isA<NoConnectionException>());
    r.fail = false;
    await m.load();
    expect(m.error, isNull);
  });
  test('older queries and disposed models ignore delayed replies', () async {
    final r = DeferredCountries(), m = CatalogueModel(r, 'Asia');
    final first = m.load(), second = m.load(search: 'Japan');
    r.requests[1].complete((items: [c], stale: false));
    await second;
    r.requests[0].complete((items: <Country>[], stale: true));
    await first;
    expect(m.items.single, c);
    expect(m.stale, false);
    final third = m.load();
    m.dispose();
    r.requests.last.complete((items: <Country>[], stale: true));
    await third;
    expect(m.items.single, c);
  });
  test('offline cache is query-specific and 500 stays visible', () async {
    final cache = MemoryCache();
    int status = 200;
    final repo = HttpCountryRepository(
      ApiClient(
        MockClient((req) async {
          expect(req.headers.containsKey('authorization'), false);
          if (status == 0) throw const SocketException('offline');
          return http.Response.bytes(
            utf8.encode(jsonEncode([c.toJson()])),
            status,
          );
        }),
        host: 'catalogue.example',
      ),
      cache,
    );
    expect((await repo.search('Japan', 'Asia')).stale, false);
    status = 0;
    expect((await repo.search('Japan', 'Asia')).stale, true);
    await expectLater(
      repo.search('Spain', 'Europe'),
      throwsA(isA<NoConnectionException>()),
    );
    status = 500;
    await expectLater(
      repo.search('Japan', 'Asia'),
      throwsA(isA<ServerException>()),
    );
  });
  test(
    'name search sends the encoded query to the API and maps 404 to empty',
    () async {
      final repo = HttpCountryRepository(
        ApiClient(
          MockClient((r) async {
            expect(r.url.pathSegments, ['name', 'south korea']);
            return http.Response('Country not found', 404);
          }),
          host: 'catalogue.test',
        ),
        MemoryCache(),
      );
      expect((await repo.search('South Korea', 'Asia')).items, isEmpty);
    },
  );
}
