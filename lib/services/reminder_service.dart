import '../data/models/booking.dart';
import '../data/models/reminder_settings.dart';

enum AlertType { event, payment }

/// Represents an in-app pop-up alert for an upcoming event or payment deadline.
class AppAlert {
  const AppAlert({
    required this.id,
    required this.bookingId,
    required this.title,
    required this.message,
    required this.targetDate,
    required this.type,
    this.isOverdue = false,
  });

  final String id;
  final String bookingId;
  final String title;
  final String message;
  final DateTime targetDate;
  final AlertType type;
  final bool isOverdue;
}

/// Pure in-app pop-up alert notification engine for Notifyloop.
/// Evaluates upcoming events and payment deadlines without OS alarm scheduling.
class ReminderService {
  ReminderService();

  final Set<String> _dismissedAlertIds = <String>{};

  bool isDismissed(String alertId) => _dismissedAlertIds.contains(alertId);

  void dismissAlert(String alertId) {
    _dismissedAlertIds.add(alertId);
  }

  void dismissAll(Iterable<AppAlert> alerts) {
    for (final alert in alerts) {
      _dismissedAlertIds.add(alert.id);
    }
  }

  void clearDismissed() {
    _dismissedAlertIds.clear();
  }

  DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  /// Builds active in-app pop-up alerts for [bookings] within [settings.advanceDays].
  List<AppAlert> buildAlertsForBookings(
    List<Booking> bookings,
    ReminderSettings settings, {
    DateTime? now,
    bool includeDismissed = false,
  }) {
    final current = now ?? DateTime.now();
    final today = _dateOnly(current);
    final windowEnd = today.add(Duration(days: settings.advanceDays));
    final alerts = <AppAlert>[];

    for (final booking in bookings) {
      if (settings.eventRemindersEnabled) {
        final eventDay = _dateOnly(booking.eventDate);
        if (!eventDay.isBefore(today) && !eventDay.isAfter(windowEnd)) {
          final daysLeft = eventDay.difference(today).inDays;
          final whenText = daysLeft == 0
              ? 'today'
              : (daysLeft == 1 ? 'tomorrow' : 'in $daysLeft days');
          final id = '${booking.id}_event';
          if (includeDismissed || !isDismissed(id)) {
            alerts.add(
              AppAlert(
                id: id,
                bookingId: booking.id,
                title: 'Upcoming ${booking.category.label}: ${booking.clientName}',
                message: 'Event is scheduled $whenText.',
                targetDate: booking.eventDate,
                type: AlertType.event,
              ),
            );
          }
        }
      }

      if (settings.paymentRemindersEnabled &&
          !booking.isPaidInFull &&
          booking.paymentDueDate != null) {
        final dueDay = _dateOnly(booking.paymentDueDate!);
        final isOverdue = dueDay.isBefore(today);
        final isWithinWindow = !dueDay.isAfter(windowEnd);

        if (isOverdue || isWithinWindow) {
          final balance =
              booking.balanceDue == booking.balanceDue.roundToDouble()
                  ? '\$${booking.balanceDue.toInt()}'
                  : '\$${booking.balanceDue.toStringAsFixed(2)}';
          final daysLeft = dueDay.difference(today).inDays;
          final whenText = isOverdue
              ? 'overdue by ${-daysLeft} ${-daysLeft == 1 ? 'day' : 'days'}'
              : (daysLeft == 0
                  ? 'due today'
                  : (daysLeft == 1 ? 'due tomorrow' : 'due in $daysLeft days'));
          final id = '${booking.id}_payment';
          if (includeDismissed || !isDismissed(id)) {
            alerts.add(
              AppAlert(
                id: id,
                bookingId: booking.id,
                title: isOverdue
                    ? 'Overdue payment: ${booking.clientName}'
                    : 'Payment reminder: ${booking.clientName}',
                message: 'Remaining balance of $balance is $whenText.',
                targetDate: booking.paymentDueDate!,
                type: AlertType.payment,
                isOverdue: isOverdue,
              ),
            );
          }
        }
      }
    }

    alerts.sort((a, b) => a.targetDate.compareTo(b.targetDate));
    return alerts;
  }
}
