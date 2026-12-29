import 'package:flutter/foundation.dart';
import '../data/local/app_storage.dart';
import '../services/reminder_service.dart';

/// Central application state for Notifyloop.
/// Starts with empty storage and zero demo bookings.
class AppState extends ChangeNotifier {
  AppState({
    required this.storage,
    required this.reminderService,
  });

  final AppStorage storage;
  final ReminderService reminderService;

  int _selectedTabIndex = 0;

  int get selectedTabIndex => _selectedTabIndex;
  int get activeBookingsCount => 0;
  int get pendingDuesCount => 0;

  void setSelectedTabIndex(int index) {
    if (_selectedTabIndex == index) return;
    _selectedTabIndex = index;
    notifyListeners();
  }
}
