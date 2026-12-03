import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/api/api_exception.dart';
import '../../core/routes.dart';
import '../../core/widgets/resource_list_view.dart';
import 'trip.dart';
import 'trip_tile.dart';
import 'trips_model.dart';

class TripsScreen extends StatelessWidget {
  const TripsScreen({super.key});
  Future<void> edit(BuildContext context, Trip trip) async {
    final saved = await Navigator.pushNamed<Trip>(
      context,
      Routes.form,
      arguments: trip,
    );
    if (context.mounted && saved != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Updated ${saved.country}')));
    }
  }

  Future<void> remove(BuildContext context, Trip trip) async {
    final model = context.read<TripsModel>();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Delete trip to ${trip.country}?'),
        content: const Text('This removes the trip from your collection.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Keep'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    try {
      await model.remove(trip.id!);
    } on ApiException catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.message)));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final m = context.watch<TripsModel>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('My trips'),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: m.loading || m.saving ? null : m.load,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Column(
        children: [
          if (m.saving) const LinearProgressIndicator(),
          Expanded(
            child: ResourceListView(
              loading: m.loading,
              error: m.error,
              empty: m.items.isEmpty,
              emptyText: 'Your itinerary is empty. Choose a country to plan your first trip.',
              actionText: 'Explore countries',
              onEmpty: () => Navigator.pop(context),
              retry: m.load,
              data: RefreshIndicator(
                onRefresh: m.load,
                child: ListView.builder(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(16),
                  itemCount: m.items.length,
                  itemBuilder: (_, i) => TripTile(
                    trip: m.items[i],
                    edit: m.saving ? null : () => edit(context, m.items[i]),
                    remove: m.saving ? null : () => remove(context, m.items[i]),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
