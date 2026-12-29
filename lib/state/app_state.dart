import 'package:flutter/foundation.dart';
import '../data/local/app_storage.dart';
import '../data/models/booking.dart';
import '../data/models/event_category.dart';
import '../data/models/payment_entry.dart';
import '../services/reminder_service.dart';

/// Central application state for Notifyloop.
/// Starts with empty storage and zero demo bookings.
class AppState extends ChangeNotifier {
  AppState({
    required this.storage,
    required this.reminderService,
  }) : _bookings = storage.loadBookings();

  final AppStorage storage;
  final ReminderService reminderService;

  final List<Booking> _bookings;
  int _selectedTabIndex = 0;
  EventCategory? _selectedCategory;

  int get selectedTabIndex => _selectedTabIndex;
  EventCategory? get selectedCategory => _selectedCategory;
  List<Booking> get bookings => List.unmodifiable(_bookings);
  int get totalBookingsCount => _bookings.length;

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
    notifyListeners();
  }

  Future<void> deleteBooking(String id) async {
    _bookings.removeWhere((b) => b.id == id);
    await storage.saveBookings(_bookings);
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
    final entry = PaymentEntry(
      id: timestamp.microsecondsSinceEpoch.toString(),
      amount: amount,
      paidAt: timestamp,
      note: note.trim(),
    );
    final updatedPayments = [entry, ...current.payments];
    final updatedTotalPaid = updatedPayments.fold(
      0.0,
      (sum, item) => sum + item.amount,
    );

    _bookings[index] = current.copyWith(
      payments: updatedPayments,
      advancePaid: updatedTotalPaid,
    );
    await storage.saveBookings(_bookings);
    notifyListeners();
  }

  Future<void> completeOnboarding() async {
    await storage.setOnboardingCompleted(true);
    notifyListeners();
  }
}
