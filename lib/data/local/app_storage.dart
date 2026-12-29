import 'package:shared_preferences/shared_preferences.dart';

/// Local storage wrapper for Notifyloop.
/// Starts completely empty with no seeded or demo records.
class AppStorage {
  AppStorage._(this._prefs);

  final SharedPreferences _prefs;

  static Future<AppStorage> init() async {
    final prefs = await SharedPreferences.getInstance();
    return AppStorage._(prefs);
  }

  SharedPreferences get prefs => _prefs;
}
