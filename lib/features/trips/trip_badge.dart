import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/routes.dart';
import 'trips_model.dart';

class TripBadge extends StatelessWidget {
  const TripBadge({super.key});
  @override
  Widget build(BuildContext context) {
    // Only a changed count should redraw this badge while the itinerary is saving.
    final count = context.select<TripsModel, int>((m) => m.items.length);
    return IconButton(
      tooltip: 'My trips',
      onPressed: () => Navigator.pushNamed(context, Routes.trips),
      icon: Badge(
        isLabelVisible: count > 0,
        label: Text('$count'),
        child: const Icon(Icons.bookmarks_outlined),
      ),
    );
  }
}
