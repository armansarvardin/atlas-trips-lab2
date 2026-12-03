import '../../core/api/api_exception.dart';
import 'trip.dart';
import 'trip_repository.dart';

class FakeTripRepository implements TripRepository {
  FakeTripRepository({this.fail = false});
  bool fail;
  int _next = 1;
  final _rows = <String, Trip>{};
  void _check() {
    if (fail) throw const NoConnectionException();
  }

  @override
  Future<List<Trip>> getAll() async {
    _check();
    return List.unmodifiable(_rows.values);
  }

  @override
  Future<Trip> getById(String id) async {
    _check();
    return _rows[id] ?? (throw const NotFoundException());
  }

  @override
  Future<Trip> create(Trip trip) async {
    _check();
    final id = '${_next++}';
    return _rows[id] = trip.copyWith(id: id);
  }

  @override
  Future<Trip> update(Trip trip) async {
    await getById(trip.id ?? '');
    return _rows[trip.id!] = trip;
  }

  @override
  Future<void> delete(String id) async {
    await getById(id);
    _rows.remove(id);
  }
}
