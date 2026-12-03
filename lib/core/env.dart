import 'package:flutter/foundation.dart';

abstract final class Env {
  static const host = String.fromEnvironment(
    'CATALOGUE_HOST',
    defaultValue: 'countries.dev',
  );
  static const tripsHost = String.fromEnvironment(
    'TRIPS_HOST',
    defaultValue: 'localhost:3443',
  );
  static const name = String.fromEnvironment('ENV', defaultValue: 'local');
  static const useFakes = bool.fromEnvironment('USE_FAKES');
  static const failFakes = bool.fromEnvironment('FAIL_FAKES');
  static const localHttp =
      kDebugMode &&
      bool.fromEnvironment('LOCAL_HTTP') &&
      tripsHost == '10.0.2.2:3182';
}
