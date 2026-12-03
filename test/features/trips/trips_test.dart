import 'dart:async';
import 'dart:convert';

import 'package:atlas_trips/core/api/api_client.dart';
import 'package:atlas_trips/core/api/api_exception.dart';
import 'package:atlas_trips/features/trips/fake_trip_repository.dart';
import 'package:atlas_trips/features/trips/http_trip_repository.dart';
import 'package:atlas_trips/features/trips/trip.dart';
import 'package:atlas_trips/features/trips/trips_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

final draft = Trip(
  countryCode: 'KAZ',
  country: 'Kazakhstan',
  date: DateTime(2027, 1, 31),
  days: 3,
  budget: 90,
  status: 'Booked',
  notes: 'Almaty',
);

class SlowRepo extends FakeTripRepository {
  final result = Completer<Trip>();
  int calls = 0;
  @override
  Future<Trip> create(Trip t) {
    calls++;
    return result.future;
  }
}

void main() {
  test(
    'trip round-trips, accepts numeric IDs, derives last day across a month',
    () {
      final t = Trip.fromJson({...draft.toJson(), 'id': 8, 'budget': 90});
      expect(t.id, '8');
      expect(t.lastDay, DateTime(2027, 2, 2));
      expect(Trip.fromJson(t.toJson()).toJson(), t.toJson());
    },
  );
  test('invalid trip date, number, and status name the specific field', () {
    for (final (key, value) in [
      ('date', '2027-02-30'),
      ('days', '3'),
      ('status', '???'),
    ]) {
      expect(
        () => Trip.fromJson({...draft.toJson(), 'id': 8, key: value}),
        throwsA(
          isA<BadResponseException>().having(
            (e) => e.field,
            'field',
            'trips.$key',
          ),
        ),
      );
    }
  });
  test('successful create/update/delete uses server records', () async {
    final r = FakeTripRepository(), m = TripsModel(r);
    await m.load();
    expect(m.items, isEmpty);
    final added = await m.save(draft);
    expect(added!.id, '1');
    await m.save(added.copyWith(notes: 'Updated'));
    expect((await r.getById('1')).notes, 'Updated');
    await m.remove('1');
    expect(m.items, isEmpty);
  });
  test('failed deletion preserves data; load reports connection and releases busy flag', () async {
    final r = FakeTripRepository(), m = TripsModel(r);
    await m.save(draft);
    r.fail = true;
    await expectLater(m.remove('1'), throwsA(isA<NoConnectionException>()));
    expect(m.items, hasLength(1));
    expect(m.saving, false);
    await m.load();
    expect(m.error, isA<NoConnectionException>());
    expect(m.loading, false);
  });
  test('double save sends one request and accepts returned changes', () async {
    final r = SlowRepo(), m = TripsModel(r);
    final first = m.save(draft);
    expect(await m.save(draft), isNull);
    r.result.complete(draft.copyWith(id: 'server-id', notes: 'server note'));
    await first;
    expect(r.calls, 1);
    expect(m.items.single.notes, 'server note');
  });
  test('HTTP CRUD methods, status codes and request shapes', () async {
    final calls = <String>[];
    final row = draft.copyWith(id: '8').toJson();
    final repo = HttpTripRepository(
      ApiClient(
        MockClient((r) async {
          calls.add('${r.method} ${r.url.path}');
          if (['POST', 'PUT'].contains(r.method)) {
            expect(r.headers['Content-Type'], contains('application/json'));
            expect(jsonDecode(r.body), isNot(contains('id')));
          }
          if (r.method == 'DELETE') return http.Response('', 204);
          return http.Response(
            jsonEncode(
              r.method == 'GET' && r.url.path == '/trips' ? [row] : row,
            ),
            r.method == 'POST' ? 201 : 200,
          );
        }),
        host: 'mock.test',
      ),
    );
    await repo.getAll();
    await repo.getById('8');
    final saved = await repo.create(draft);
    await repo.update(saved);
    await repo.delete('8');
    expect(calls, [
      'GET /trips',
      'GET /trips/8',
      'POST /trips',
      'PUT /trips/8',
      'DELETE /trips/8',
    ]);
  });
}
