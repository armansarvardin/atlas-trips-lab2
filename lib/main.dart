import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/api/api_client.dart';
import 'core/api/transport.dart';
import 'core/env.dart';
import 'core/routes.dart';
import 'core/storage/secure_store.dart';
import 'features/account/about_screen.dart';
import 'features/account/auth_model.dart';
import 'features/account/fake_session_repository.dart';
import 'features/account/http_session_repository.dart';
import 'features/account/login_screen.dart';
import 'features/account/session_repository.dart';
import 'features/account/settings_model.dart';
import 'features/account/settings_screen.dart';
import 'features/catalogue/catalogue_model.dart';
import 'features/catalogue/catalogue_screen.dart';
import 'features/catalogue/country.dart';
import 'features/catalogue/country_cache.dart';
import 'features/catalogue/country_detail.dart';
import 'features/catalogue/country_repository.dart';
import 'features/catalogue/fake_country_repository.dart';
import 'features/catalogue/http_country_repository.dart';
import 'features/trips/fake_trip_repository.dart';
import 'features/trips/http_trip_repository.dart';
import 'features/trips/trip.dart';
import 'features/trips/trip_form.dart';
import 'features/trips/trip_repository.dart';
import 'features/trips/trips_model.dart';
import 'features/trips/trips_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  const store = SecureStore(
    key: Env.useFakes ? 'atlas.fake.session' : 'atlas.session.${Env.tripsHost}',
  );
  final settings = await SettingsModel.restore(SharedPreferencesAsync());
  final CountryRepository countries;
  final SessionRepository session;
  final TripRepository Function() trips;
  if (Env.useFakes) {
    countries = FakeCountryRepository(fail: Env.failFakes);
    session = FakeSessionRepository(store);
    trips = () => FakeTripRepository(fail: Env.failFakes);
  } else {
    final api = ApiClient(
      await tripsTransport(Env.tripsHost),
      host: Env.tripsHost,
      store: store,
      localHttp: Env.localHttp,
    );
    countries = HttpCountryRepository(
      ApiClient(publicTransport(), host: Env.host),
      CountryCache(),
    );
    session = HttpSessionRepository(api, store);
    trips = () => HttpTripRepository(api);
  }
  final auth = AuthModel(session, signedIn: await store.readToken() != null);
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: auth),
        ChangeNotifierProvider.value(value: settings),
      ],
      child: AtlasApp(countries, trips),
    ),
  );
}

class AtlasApp extends StatelessWidget {
  const AtlasApp(this.countries, this.trips, {super.key});
  final CountryRepository countries;
  final TripRepository Function() trips;
  Route<dynamic> route(RouteSettings settings) {
    final args = settings.arguments;
    switch (settings.name) {
      case Routes.detail:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => CountryDetail(args! as Country),
        );
      case Routes.settings:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const SettingsScreen(),
        );
      case Routes.trips:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const TripsScreen(),
        );
      case Routes.about:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const AboutScreen(),
        );
      case Routes.form:
        final initial = args is Trip
            ? args
            : Trip(
                country: (args! as Country).name,
                countryCode: (args as Country).code,
                date: DateTime.now(),
                days: 1,
                budget: 0,
                status: 'Planned',
                notes: '',
              );
        return MaterialPageRoute<Trip>(
          settings: settings,
          builder: (_) => TripForm(initial),
        );
      default:
        throw StateError('Unknown route ${settings.name}');
    }
  }

  @override
  Widget build(BuildContext context) {
    final active = context.watch<AuthModel>().signedIn;
    final prefs = context.watch<SettingsModel>();
    return MultiProvider(
      key: ValueKey(active),
      providers: [
        ChangeNotifierProvider(
          create: (_) => CatalogueModel(countries, prefs.region)..load(),
        ),
        ChangeNotifierProvider(create: (_) => TripsModel(trips())..load()),
      ],
      child: MaterialApp(
        title: 'Atlas Trips',
        debugShowCheckedModeBanner: false,
        theme: theme(Brightness.light),
        darkTheme: theme(Brightness.dark),
        themeMode: prefs.dark ? ThemeMode.dark : ThemeMode.light,
        home: active ? const CatalogueScreen() : const LoginScreen(),
        onGenerateRoute: route,
      ),
    );
  }

  ThemeData theme(Brightness b) => ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color(0xff196360),
      brightness: b,
    ),
    inputDecorationTheme: const InputDecorationTheme(
      border: OutlineInputBorder(),
      contentPadding: EdgeInsets.all(14),
    ),
    useMaterial3: true,
  );
}
