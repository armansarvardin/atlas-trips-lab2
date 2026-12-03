import '../../core/api/api_client.dart';
import '../../core/api/json_fields.dart';
import 'trip.dart';
import 'trip_repository.dart';

class HttpTripRepository implements TripRepository {
  HttpTripRepository(this.api);
  final ApiClient api;
  Trip _trip(dynamic raw) => Trip.fromJson(object(raw, 'trips'));
  @override
  Future<List<Trip>> getAll() async =>
      rows(await api.request('GET', '/trips'), 'trips', Trip.fromJson);
  @override
  Future<Trip> getById(String id) async =>
      _trip(await api.request('GET', '/trips/$id'));
  @override
  Future<Trip> create(Trip draft) async => _trip(
    await api.request(
      'POST',
      '/trips',
      body: draft.toJson()..remove('id'),
      accept: [201],
    ),
  );
  @override
  Future<Trip> update(Trip trip) async => _trip(
    await api.request(
      'PUT',
      '/trips/${trip.id}',
      body: trip.toJson()..remove('id'),
    ),
  );
  @override
  Future<void> delete(String id) async {
    await api.request('DELETE', '/trips/$id', accept: [200, 204]);
  }
}
