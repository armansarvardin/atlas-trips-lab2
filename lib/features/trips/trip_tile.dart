import 'package:flutter/material.dart';

import 'trip.dart';

class TripTile extends StatelessWidget {
  const TripTile({
    super.key,
    required this.trip,
    required this.edit,
    required this.remove,
  });
  final Trip trip;
  final VoidCallback? edit, remove;
  @override
  Widget build(BuildContext context) => Card(
    child: ListTile(
      title: Text(trip.country),
      subtitle: Text(
        '${trip.status} · ${trip.dateLabel} – ${Trip.isoDay(trip.lastDay)}\n${trip.days} days · USD ${trip.budget.toStringAsFixed(2)}',
      ),
      isThreeLine: true,
      onTap: edit,
      trailing: PopupMenuButton<String>(
        enabled: edit != null,
        onSelected: (v) => v == 'edit' ? edit?.call() : remove?.call(),
        itemBuilder: (_) => const [
          PopupMenuItem(value: 'edit', child: Text('Edit')),
          PopupMenuItem(value: 'delete', child: Text('Delete')),
        ],
      ),
    ),
  );
}
