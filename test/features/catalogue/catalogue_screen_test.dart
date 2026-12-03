import 'package:atlas_trips/features/catalogue/catalogue_model.dart';
import 'package:atlas_trips/features/catalogue/catalogue_screen.dart';
import 'package:atlas_trips/features/catalogue/fake_country_repository.dart';
import 'package:atlas_trips/features/trips/fake_trip_repository.dart';
import 'package:atlas_trips/features/trips/trips_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets(
    'catalogue Retry goes from offline to country data and changes layout at 600',
    (t) async {
      final r = FakeCountryRepository(fail: true),
          m = CatalogueModel(r, 'Asia');
      await m.load();
      await t.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider.value(value: m),
            ChangeNotifierProvider(
              create: (_) => TripsModel(FakeTripRepository()),
            ),
          ],
          child: const MaterialApp(home: CatalogueScreen()),
        ),
      );
      expect(find.textContaining('No connection'), findsOneWidget);
      r.fail = false;
      await t.tap(find.text('Retry'));
      await t.pumpAndSettle();
      expect(find.textContaining('Kazakhstan'), findsOneWidget);
      expect(find.byType(GridView), findsOneWidget);
      await t.binding.setSurfaceSize(const Size(390, 760));
      addTearDown(() => t.binding.setSurfaceSize(null));
      await t.pump();
      expect(find.byType(ListView), findsOneWidget);
    },
  );
}
