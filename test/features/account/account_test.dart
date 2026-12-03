import 'package:atlas_trips/core/api/api_exception.dart';
import 'package:atlas_trips/features/account/auth_model.dart';
import 'package:atlas_trips/features/account/session_repository.dart';
import 'package:atlas_trips/features/account/settings_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SessionStub implements SessionRepository {
  bool fail = false;
  @override
  Future<void> login(String email, String pass) async {
    if (fail) throw const NoConnectionException();
  }

  @override
  Future<void> logout() async {}
}

class Prefs extends Fake implements SharedPreferencesAsync {
  final data = <String, Object>{};
  @override
  Future<bool?> getBool(String k) async => data[k] as bool?;
  @override
  Future<String?> getString(String k) async => data[k] as String?;
  @override
  Future<void> setBool(String k, bool v) async {
    data[k] = v;
  }

  @override
  Future<void> setString(String k, String v) async {
    data[k] = v;
  }
}

void main() {
  test('successful login and logout update the route state', () async {
    final m = AuthModel(SessionStub(), signedIn: false);
    await m.login('a', 'b');
    expect(m.signedIn, true);
    await m.logout();
    expect(m.signedIn, false);
  });
  test('failed login stays signed out; retry clears error', () async {
    final s = SessionStub()..fail = true;
    final m = AuthModel(s, signedIn: false);
    await m.login('a', 'b');
    expect(m.error, isA<NoConnectionException>());
    expect(m.signedIn, false);
    expect(m.busy, false);
    s.fail = false;
    await m.login('a', 'b');
    expect(m.error, isNull);
  });
  test('settings restore defaults and persist theme, region, avatar', () async {
    final p = Prefs();
    final m = await SettingsModel.restore(p);
    expect(m.dark, false);
    expect(m.region, 'Asia');
    await m.setDark(true);
    await m.setRegion('Europe');
    await m.setAvatar('/photo.jpg');
    final reopened = await SettingsModel.restore(p);
    expect(reopened.dark, true);
    expect(reopened.region, 'Europe');
    expect(reopened.avatar, '/photo.jpg');
  });
  test('removed or unknown saved region falls back to Asia', () async {
    final p = Prefs()..data['region'] = 'Unknown';
    expect((await SettingsModel.restore(p)).region, 'Asia');
  });
}
