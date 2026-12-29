import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import '../data/local/app_storage.dart';
import '../data/models/booking.dart';
import '../data/models/event_category.dart';
import '../data/models/payment_entry.dart';
import '../data/models/reminder_settings.dart';
import '../services/csv_export_service.dart';
import '../services/reminder_service.dart';

/// Central application state for Notifyloop.
/// Starts with empty storage and zero demo bookings.
class AppState extends ChangeNotifier {
  AppState({
    required this.storage,
    required this.reminderService,
    this.csvExportService = const CsvExportService(),
  })  : _bookings = storage.loadBookings(),
        _reminderSettings = storage.loadReminderSettings();

  final AppStorage storage;
  final ReminderService reminderService;
  final CsvExportService csvExportService;

  final List<Booking> _bookings;
  ReminderSettings _reminderSettings;
  int _selectedTabIndex = 0;
  EventCategory? _selectedCategory;

  int get selectedTabIndex => _selectedTabIndex;
  EventCategory? get selectedCategory => _selectedCategory;
  ReminderSettings get reminderSettings => _reminderSettings;
  List<Booking> get bookings => List.unmodifiable(_bookings);
  int get totalBookingsCount => _bookings.length;

  List<ScheduledReminder> get scheduledReminders =>
      reminderService.buildRemindersForBookings(_bookings, _reminderSettings);

  int get upcomingEventsCount {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return _bookings.where((b) {
      final eventDay = DateTime(
        b.eventDate.year,
        b.eventDate.month,
        b.eventDate.day,
      );
      return !eventDay.isBefore(today);
    }).length;
  }

  double get outstandingAmount =>
      _bookings.fold(0, (sum, b) => sum + b.balanceDue);

  double get collectedAmount =>
      _bookings.fold(0, (sum, b) => sum + b.totalPaid);

  bool get hasCompletedOnboarding => storage.hasCompletedOnboarding;

  void setSelectedTabIndex(int index) {
    if (_selectedTabIndex == index) return;
    _selectedTabIndex = index;
    notifyListeners();
  }

  void toggleCategory(EventCategory category) {
    _selectedCategory = _selectedCategory == category ? null : category;
    notifyListeners();
  }

  Future<void> addBooking(Booking booking) async {
    _bookings.insert(0, booking);
    await storage.saveBookings(_bookings);
    await reminderService.syncReminders(_bookings, _reminderSettings);
    notifyListeners();
  }

  Booking? findBookingById(String id) {
    for (final booking in _bookings) {
      if (booking.id == id) return booking;
    }
    return null;
  }

  Future<void> updateBooking(Booking updated) async {
    final index = _bookings.indexWhere((b) => b.id == updated.id);
    if (index == -1) return;
    _bookings[index] = updated;
    await storage.saveBookings(_bookings);
    await reminderService.syncReminders(_bookings, _reminderSettings);
    notifyListeners();
  }

  Future<void> deleteBooking(String id) async {
    _bookings.removeWhere((b) => b.id == id);
    await storage.saveBookings(_bookings);
    await reminderService.syncReminders(_bookings, _reminderSettings);
    notifyListeners();
  }

  Future<void> recordPayment({
    required String bookingId,
    required double amount,
    String note = '',
    DateTime? paidAt,
  }) async {
    final index = _bookings.indexWhere((b) => b.id == bookingId);
    if (index == -1) return;

    final current = _bookings[index];
    final timestamp = paidAt ?? DateTime.now();
    final basePayments = current.payments.isEmpty && current.advancePaid > 0
        ? [
            PaymentEntry(
              id: '${current.id}_initial',
              amount: current.advancePaid,
              paidAt: current.createdAt,
              note: 'Initial advance',
            ),
          ]
        : current.payments;

    final entry = PaymentEntry(
      id: timestamp.microsecondsSinceEpoch.toString(),
      amount: amount,
      paidAt: timestamp,
      note: note.trim(),
    );
    final updatedPayments = [entry, ...basePayments];
    final updatedTotalPaid = updatedPayments.fold(
      0.0,
      (sum, item) => sum + item.amount,
    );

    _bookings[index] = current.copyWith(
      payments: updatedPayments,
      advancePaid: updatedTotalPaid,
    );
    await storage.saveBookings(_bookings);
    await reminderService.syncReminders(_bookings, _reminderSettings);
    notifyListeners();
  }

  Future<void> updateReminderSettings(ReminderSettings updated) async {
    _reminderSettings = updated;
    await storage.saveReminderSettings(updated);
    await reminderService.syncReminders(_bookings, _reminderSettings);
    notifyListeners();
  }

  Future<void> requestNotificationPermissions() async {
    await reminderService.requestPermissions();
  }

  Future<void> syncRemindersNow() async {
    await reminderService.syncReminders(_bookings, _reminderSettings);
    notifyListeners();
  }

  Future<void> sendTestNotification() async {
    await reminderService.sendTestNotification();
  }

  /// Exports all bookings and reminder settings as a formatted JSON backup.
  String exportBackupJson() {
    final payload = {
      'app': 'Notifyloop',
      'version': 1,
      'exportedAt': DateTime.now().toIso8601String(),
      'reminderSettings': _reminderSettings.toJson(),
      'bookings': _bookings.map((b) => b.toJson()).toList(),
    };
    return const JsonEncoder.withIndent('  ').convert(payload);
  }

  /// Parses a JSON backup string and returns its booking and payment counts
  /// without modifying current state. Throws if the JSON is invalid.
  ({int bookingsCount, int paymentsCount}) previewBackupJson(String rawJson) {
    final decoded = jsonDecode(rawJson) as Map<String, dynamic>;
    final rawBookings = decoded['bookings'] as List<dynamic>? ?? const [];
    final parsed = rawBookings
        .map((item) => Booking.fromJson(item as Map<String, dynamic>))
        .toList();
    final paymentsCount = parsed.fold<int>(
      0,
      (sum, booking) => sum + booking.payments.length,
    );
    return (bookingsCount: parsed.length, paymentsCount: paymentsCount);
  }

  /// Restores bookings and reminder settings from a JSON backup string.
  /// Returns the number of restored bookings.
  Future<int> restoreBackupJson(String rawJson) async {
    final decoded = jsonDecode(rawJson) as Map<String, dynamic>;
    final rawBookings = decoded['bookings'] as List<dynamic>? ?? const [];
    final restoredBookings = rawBookings
        .map((item) => Booking.fromJson(item as Map<String, dynamic>))
        .toList();

    final rawSettings = decoded['reminderSettings'] as Map<String, dynamic>?;
    final restoredSettings = rawSettings != null
        ? ReminderSettings.fromJson(rawSettings)
        : _reminderSettings;

    _bookings
      ..clear()
      ..addAll(restoredBookings);
    _reminderSettings = restoredSettings;

    await storage.saveBookings(_bookings);
    await storage.saveReminderSettings(_reminderSettings);
    await reminderService.syncReminders(_bookings, _reminderSettings);
    notifyListeners();
    return _bookings.length;
  }

  /// Exports all bookings as RFC-4180 compatible CSV text.
  String exportBookingsCsv() {
    final buffer = StringBuffer();
    buffer.writeln(
      'Client Name,Event Date,Category,Total Price,Total Paid,Balance Due,Payment Status,Payment Due Date,Notes',
    );
    for (final b in _bookings) {
      final fields = [
        b.clientName,
        b.eventDate.toIso8601String().split('T').first,
        b.category.label,
        b.totalPrice.toStringAsFixed(2),
        b.totalPaid.toStringAsFixed(2),
        b.balanceDue.toStringAsFixed(2),
        b.paymentStatus.label,
        b.paymentDueDate?.toIso8601String().split('T').first ?? '',
        b.notes,
      ].map(_escapeCsv);
      buffer.writeln(fields.join(','));
    }
    return buffer.toString();
  }

  /// Writes all booking records to a `.csv` file and shares it.
  /// Returns the generated file path.
  Future<String> exportAndShareBookingsCsv({Directory? directory}) async {
    final csv = exportBookingsCsv();
    final file = await csvExportService.exportAndShare(
      csv,
      directory: directory,
    );
    return file.path;
  }

  String _escapeCsv(String value) {
    final needsQuotes =
        value.contains(',') || value.contains('"') || value.contains('\n');
    if (!needsQuotes) return value;
    return '"${value.replaceAll('"', '""')}"';
  }

  Future<void> completeOnboarding() async {
    await storage.setOnboardingCompleted(true);
    notifyListeners();
  }
}
