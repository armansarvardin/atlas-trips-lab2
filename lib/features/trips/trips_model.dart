import '../../core/list_model.dart';
import 'trip.dart';
import 'trip_repository.dart';

class TripsModel extends ListModel<Trip> {
  TripsModel(this.repo);
  final TripRepository repo;
  bool saving = false;
  Future<void> load() async {
    if (!saving) await fetch(repo.getAll);
  }

  Future<Trip?> save(Trip draft) async {
    if (saving || loading) return null;
    saving = true;
    changed();
    try {
      final saved = draft.id == null
          ? await repo.create(draft)
          : await repo.update(draft);
      items = List.unmodifiable([
        saved,
        ...items.where((i) => i.id != saved.id),
      ]);
      error = null;
      return saved;
    } finally {
      saving = false;
      changed();
    }
  }

  Future<void> remove(String id) async {
    if (saving || loading) return;
    saving = true;
    changed();
    try {
      await repo.delete(id);
      items = List.unmodifiable(items.where((e) => e.id != id));
    } finally {
      saving = false;
      changed();
    }
  }
}
