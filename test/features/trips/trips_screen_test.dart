import 'package:atlas_trips/features/trips/fake_trip_repository.dart';
import 'package:atlas_trips/features/trips/trips_model.dart';
import 'package:atlas_trips/features/trips/trips_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets(
    'trip list shows an error and Retry recovers to actionable empty state',
    (t) async {
      final r = FakeTripRepository(fail: true), m = TripsModel(r);
      await m.load();
      await t.pumpWidget(
        ChangeNotifierProvider.value(
          value: m,
          child: const MaterialApp(home: TripsScreen()),
        ),
      );
      expect(find.textContaining('No connection'), findsOneWidget);
      r.fail = false;
      await t.tap(find.text('Retry'));
      await t.pumpAndSettle();
      expect(find.text('Explore countries'), findsOneWidget);
    },
  );
}
