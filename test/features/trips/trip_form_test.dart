import 'package:atlas_trips/features/trips/fake_trip_repository.dart';
import 'package:atlas_trips/features/trips/trip.dart';
import 'package:atlas_trips/features/trips/trip_form.dart';
import 'package:atlas_trips/features/trips/trips_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

void main() {
  final draft = Trip(
    countryCode: 'JPN',
    country: 'Japan',
    date: DateTime(2027, 4, 9),
    days: 3,
    budget: 120,
    status: 'Planned',
    notes: '',
  );
  Future<TripsModel> open(WidgetTester t) async {
    final model = TripsModel(FakeTripRepository());
    await t.pumpWidget(
      ChangeNotifierProvider.value(
        value: model,
        child: MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () => Navigator.push<Trip>(
                  context,
                  MaterialPageRoute(builder: (_) => TripForm(draft)),
                ),
                child: const Text('Start'),
              ),
            ),
          ),
        ),
      ),
    );
    await t.tap(find.text('Start'));
    await t.pumpAndSettle();
    return model;
  }

  testWidgets('restoring the original values allows a clean back', (t) async {
    await open(t);
    final field = find.byType(TextFormField).at(1);
    await t.enterText(field, '6');
    await t.pump();
    await t.pageBack();
    await t.pumpAndSettle();
    expect(find.text('Discard changes?'), findsOneWidget);
    await t.tap(find.text('Keep editing'));
    await t.pumpAndSettle();
    await t.enterText(field, '3');
    await t.pump();
    await t.pageBack();
    await t.pumpAndSettle();
    expect(find.text('Start'), findsOneWidget);
  });
  testWidgets('invalid days block save; valid save returns without discard', (
    t,
  ) async {
    final model = await open(t);
    final field = find.byType(TextFormField).at(1);
    await t.enterText(field, '0');
    final save = find.text('Save trip');
    await t.ensureVisible(save);
    await t.tap(save);
    await t.pumpAndSettle();
    expect(find.text('Enter 1–365 days'), findsOneWidget);
    expect(model.items, isEmpty);
    await t.enterText(field, '4');
    await t.ensureVisible(save);
    await t.tap(save);
    await t.pumpAndSettle();
    expect(find.text('Start'), findsOneWidget);
    expect(model.items.single.days, 4);
  });
  test('an unsaved trip round-trips with a nullable id', () {
    expect(Trip.fromJson(draft.toJson()).toJson(), draft.toJson());
  });
}
