import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsModel extends ChangeNotifier {
  SettingsModel(
    this.prefs, {
    required this.dark,
    required this.region,
    this.avatar,
  });
  final SharedPreferencesAsync prefs;
  static const regions = ['Asia', 'Europe', 'Africa', 'Americas', 'Oceania'];
  bool dark;
  String region;
  String? avatar;
  static Future<SettingsModel> restore(SharedPreferencesAsync prefs) async {
    final region = await prefs.getString('region');
    return SettingsModel(
      prefs,
      dark: await prefs.getBool('dark') ?? false,
      region: regions.contains(region) ? region! : 'Asia',
      avatar: await prefs.getString('avatar'),
    );
  }

  Future<void> setDark(bool v) async {
    dark = v;
    notifyListeners();
    await prefs.setBool('dark', v);
  }

  Future<void> setRegion(String v) async {
    region = v;
    notifyListeners();
    await prefs.setString('region', v);
  }

  Future<void> setAvatar(String v) async {
    avatar = v;
    notifyListeners();
    await prefs.setString('avatar', v);
  }
}
