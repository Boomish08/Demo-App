import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/booking.dart';
import '../models/reminder_settings.dart';

/// Local storage wrapper for Notifyloop.
/// Starts completely empty with no seeded or demo records.
class AppStorage {
  AppStorage._(this._prefs);

  static const String _onboardingCompleteKey = 'onboarding_complete';
  static const String _bookingsKey = 'bookings_list';
  static const String _reminderSettingsKey = 'reminder_settings';

  final SharedPreferences _prefs;

  static Future<AppStorage> init() async {
    final prefs = await SharedPreferences.getInstance();
    return AppStorage._(prefs);
  }

  SharedPreferences get prefs => _prefs;

  bool get hasCompletedOnboarding =>
      _prefs.getBool(_onboardingCompleteKey) ?? false;

  Future<void> setOnboardingCompleted(bool value) async {
    await _prefs.setBool(_onboardingCompleteKey, value);
  }

  List<Booking> loadBookings() {
    final raw = _prefs.getString(_bookingsKey);
    if (raw == null || raw.isEmpty) return [];
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((item) => Booking.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveBookings(List<Booking> bookings) async {
    final encoded = jsonEncode(bookings.map((b) => b.toJson()).toList());
    await _prefs.setString(_bookingsKey, encoded);
  }

  ReminderSettings loadReminderSettings() {
    final raw = _prefs.getString(_reminderSettingsKey);
    if (raw == null || raw.isEmpty) return const ReminderSettings();
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    return ReminderSettings.fromJson(decoded);
  }

  Future<void> saveReminderSettings(ReminderSettings settings) async {
    await _prefs.setString(
      _reminderSettingsKey,
      jsonEncode(settings.toJson()),
    );
  }
}
